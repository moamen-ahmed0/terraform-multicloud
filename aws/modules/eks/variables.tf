# ------------------------------------------------------------------
# EKS module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name, used in resource names (e.g. staging)."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "subnet_ids" {
  type        = map(list(string))
  description = "Map of subnet name to subnet IDs, from the network module's subnet_ids output."
}

variable "subnet_names" {
  description = "Which subnets (keys of subnet_ids) to use: control_plane for the EKS-managed ENIs, nodes for worker nodes."
  type = object({
    control_plane = optional(string, "cp-subnet")
    nodes         = optional(list(string), ["workload-subnet"])
  })
  default = {}
}

variable "node_groups_file" {
  type        = string
  description = "Path to a YAML file with a top-level node_groups map (instance_type, min_size, max_size, desired_size, optional subnet)."
}

variable "cluster_version" {
  type        = string
  default     = "1.36"
  description = "Kubernetes version of the cluster."
}

variable "endpoint_public_access" {
  type        = bool
  default     = true
  description = "Make the Kubernetes API endpoint reachable from the internet."
}

variable "node_security_group_additional_rules" {
  type        = any
  default     = {}
  description = "Extra rules for the node security group, in the terraform-aws-modules/eks format."
}

variable "node_group_ami_id" {
  type        = string
  default     = ""
  description = "Optional custom AMI ID for node groups. When empty, EKS uses the default AMI for AL2023_x86_64_STANDARD."
}

variable "volume_size" {
  type        = number
  default     = 30
  description = "Root volume size (GB) of the worker nodes."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
