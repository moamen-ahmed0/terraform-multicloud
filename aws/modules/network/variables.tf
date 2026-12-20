# ------------------------------------------------------------------
# Network module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name, used in resource names (e.g. staging)."
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "CIDR block of the VPC."
}

variable "subnets_file" {
  type        = string
  description = "Path to the YAML subnet plan: subnets, vpn_subnets and associations (see example/subnets.yaml)."
}

variable "subnet_names" {
  description = "Which subnet (a key of the subnets file) plays each role. public also holds the NAT gateway."
  type = object({
    public      = optional(string, "public-subnet")
    internal_lb = optional(string, "internal-lb-subnet")
    eks_nodes   = optional(list(string), ["workload-subnet"])
  })
  default = {}
}

variable "eks_cluster_name" {
  type        = string
  default     = null
  description = "EKS cluster name. When set, the eks_nodes subnets get the kubernetes.io/cluster/<name> = shared tag."
}

variable "create_s3_vpc_endpoint" {
  type        = bool
  default     = false
  description = "Create an S3 gateway VPC endpoint attached to all module route tables."
}

variable "s3_endpoint_additional_route_table_ids" {
  type        = list(string)
  default     = []
  description = "Extra route table IDs (created outside this module) to attach to the S3 gateway endpoint."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
