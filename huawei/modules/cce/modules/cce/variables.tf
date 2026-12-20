# ------------------------------------------------------------------
# CCE / CCE module: inputs
# ------------------------------------------------------------------
variable "vpc_id" {
  description = "VPC ID where the CCE cluster will be created."
  type        = string
}

variable "environment" {
  type        = string
  description = "The environment name (e.g., dev, demo, prod)."
  default     = ""
}

variable "subnet_cidrs" {
  description = "List of subnet CIDRs for the CCE cluster."
  type        = map(string)
  default     = {}
}

variable "subnet_ids" {
  description = "List of subnet IDs for the CCE cluster."
  type        = map(string)
  default     = {}
}

variable "cluster_version" {
  description = "Kubernetes cluster version."
  type        = string
  default     = "v1.35"
}

variable "enable_public_endpoint" {
  type        = bool
  description = "Bind an EIP to the kube-apiserver so kubectl works from outside the VPC."
  default     = false
}

variable "common_tags" {
  type        = map(string)
  description = "Shared tags. The pool merges in its own Name tag."
  default     = {}
}

variable "subnet_names" {
  description = "Which subnet (a key of subnet_ids) to use for each CCE role."
  type = object({
    cp   = optional(string, "cp-subnet")
    pods = optional(string, "pods-subnet")
  })
  default = {}
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
