# ------------------------------------------------------------------
# EKS module: resources
# ------------------------------------------------------------------

# ==============================================================================
# Data Sources
# ==============================================================================

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

# ==============================================================================
# Locals
# ==============================================================================
# Cluster name, private/infra subnet grouping, common tags, and AMI selection.

locals {
  name = "${local.base_name}-eks"

  # Subnets for the EKS control-plane ENIs (passed as control_plane_subnet_ids)
  infra_subnets = var.subnet_ids[var.subnet_names.control_plane]

  # Subnets where worker nodes run (passed to the EKS module as subnet_ids)
  private_subnets = flatten([for name in var.subnet_names.nodes : var.subnet_ids[name]])

  # Worker node groups (config/node_groups.yaml)
  node_groups = yamldecode(file(var.node_groups_file)).node_groups

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Module      = "eksCluster-module"
    Team        = "platform/infrastructure"
  }
}

# ==============================================================================
# IAM Policies
# ==============================================================================
# Standalone IAM policies consumed by the cluster and node groups.
# this policy is used for passing iam roles to the pods using EKS Pod
# identity agent
resource "aws_iam_policy" "pass_role_policy" {
  name        = "${local.name}-pass-role-policy"
  description = "Allows passing of specific IAM roles"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "iam:PassRole"
        Resource = [
          "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/*-role"
        ]
      }
    ]
  })
}

# ==============================================================================
# KMS Keys
# ==============================================================================
# Customer-managed keys: one for secrets encryption, one for node EBS volumes.
# Cluster encryption key (used for EKS secrets encryption)
module "kms" {
  source  = "terraform-aws-modules/kms/aws"
  version = "4.2.2"

  aliases               = ["eks/${local.name}"]
  description           = "${local.name} cluster encryption key"
  enable_default_policy = true
  key_owners            = [data.aws_caller_identity.current.arn]

  tags = local.tags
}

# Key used to encrypt EKS managed node group EBS volumes
module "ebs_kms_key" {
  source  = "terraform-aws-modules/kms/aws"
  version = "4.2.2"

  description = "Customer managed key to encrypt EKS managed node group volumes"

  # Policy
  key_administrators = [data.aws_caller_identity.current.arn]

  key_service_roles_for_autoscaling = [
    # required for the ASG to manage encrypted volumes for nodes
    "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling",
    # required for the cluster / persistentvolume-controller to create encrypted PVCs
    module.eks.cluster_iam_role_arn,
  ]

  # Aliases
  aliases = ["eks/${local.name}/ebs"]

  tags = local.tags
}

# ==============================================================================
# EKS Module
# ==============================================================================
# Control plane, addons, networking, and self-managed worker node groups.

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  # --- Cluster basics ---
  name                   = local.name
  kubernetes_version     = var.cluster_version
  endpoint_public_access = var.endpoint_public_access

  # --- Networking ---
  vpc_id                   = var.vpc_id
  subnet_ids               = local.private_subnets # worker nodes
  control_plane_subnet_ids = local.infra_subnets   # EKS-managed ENIs

  # Extra node-to-node security group rules (self = same SG)
  node_security_group_additional_rules = var.node_security_group_additional_rules

  # --- Secrets encryption (external KMS key, see module "kms") ---
  create_kms_key = false
  encryption_config = {
    resources        = ["secrets"]
    provider_key_arn = module.kms.key_arn
  }

  # --- Cluster addons (pinned versions) ---
  addons = {
    coredns = {
      # most_recent = true
      addon_version = "v1.14.3-eksbuild.3"
    }
    kube-proxy = {
      # most_recent = true
      addon_version = "v1.36.0-eksbuild.9"

    }
    vpc-cni = {
      # most_recent = true
      addon_version = "v1.22.3-eksbuild.1"
    }
    aws-ebs-csi-driver = {
      # most_recent = true
      addon_version = "v1.62.0-eksbuild.1"
    }
    eks-pod-identity-agent = {
      # most_recent = true
      addon_version = "v1.3.10-eksbuild.3"
    }
  }

  # --- Worker node groups (one per cluster scope) ---
  self_managed_node_groups = {
    for key, value in local.node_groups :
    key =>
    {
      # --- Naming ---
      name = "${local.base_name}-${key}-ng"

      # --- Compute & sizing ---
      ami_id        = var.node_group_ami_id != "" ? var.node_group_ami_id : null
      ami_type      = "AL2023_x86_64_STANDARD"
      instance_type = value["instance_type"]
      subnet_ids    = var.subnet_ids[try(value["subnet"], var.subnet_names.nodes[0])]
      min_size      = value["min_size"]
      max_size      = value["max_size"]
      desired_size  = value["desired_size"]

      # --- Instance metadata (IMDSv2 only) ---
      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = 2
        instance_metadata_tags      = "disabled"
      }

      # --- Cluster-autoscaler discovery tags ---
      autoscaling_group_tags = {
        "k8s.io/cluster-autoscaler/enabled" : true,
        "k8s.io/cluster-autoscaler/${local.name}" : "owned",
      }

      # --- Node bootstrap (kubelet eviction + scope label) ---
      cloudinit_pre_nodeadm = [
        {
          content_type = "application/node.eks.aws"
          content      = <<-EOT
          ---
          apiVersion: node.eks.aws/v1alpha1
          kind: NodeConfig
          spec:
            kubelet:
              config:
                shutdownGracePeriod: 30s
                evictionHard:
                  nodefs.available: "5%"
                  nodefs.inodesFree: "5%"
                  imagefs.available: "1%"
                  imagefs.inodesFree: "1%"
              flags:
                - --node-labels=scope=${key}
        EOT
        }
      ]

      # --- Storage (encrypted root volume) ---
      block_device_mappings = {
        xvda = {
          device_name = "/dev/xvda"
          ebs = {
            volume_size           = var.volume_size
            volume_type           = "gp2"
            encrypted             = true
            kms_key_id            = module.ebs_kms_key.key_arn
            delete_on_termination = true
          }
        }
      }

      # --- Launch template ---
      use_name_prefix                 = true
      launch_template_name            = "${local.base_name}-${key}-ng-template"
      launch_template_use_name_prefix = true
      launch_template_description     = "${var.environment} ${key} self managed node group launch template"
      ebs_optimized                   = true
      enable_monitoring               = true

      # --- Node cycling (rolling replacement on launch-template changes) ---
      # Automatically replace EC2 instances when the launch template changes.
      # Performs a rolling update to minimize downtime.
      instance_refresh = {
        strategy = "Rolling"
        preferences = {
          min_healthy_percentage = 100 # Keep all existing nodes healthy before terminating any.
          max_healthy_percentage = 110 # Allow up to 10% extra capacity during the rollout.
          instance_warmup        = 300 # Wait 5 minutes for each new instance to become healthy.
        }
      }

      # --- Node IAM role ---
      create_iam_role          = true
      iam_role_name            = "${local.base_name}-${key}-ng-iam-role"
      iam_role_use_name_prefix = false
      iam_role_description     = "${var.environment} ${key} self managed node group iam role"
      iam_role_tags = {
        environment = var.environment
        scope       = key
      }
      iam_role_additional_policies = {
        AmazonEC2ContainerRegistryReadOnly = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
        AmazonSSMManagedInstanceCore       = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
        AmazonEBSCSIDriverPolicy           = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
        IamPassRolePolicy                  = aws_iam_policy.pass_role_policy.arn
      }
    }
  }
}

# ==============================================================================
# Cluster Autoscaler
# ==============================================================================
# IRSA role + IAM for the cluster-autoscaler to scale node groups.

module "cluster_autoscaler_irsa_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts"
  version = "6.12.0"

  name                             = "${local.base_name}-eks-cluster-autoscaler"
  use_name_prefix                  = false
  attach_cluster_autoscaler_policy = true
  cluster_autoscaler_cluster_names = [module.eks.cluster_name]

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:cluster-autoscaler"]
    }
  }
}
