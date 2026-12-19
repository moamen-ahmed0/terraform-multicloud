# ------------------------------------------------------------------
# Cloudflare Tunnel module: inputs
# ------------------------------------------------------------------

variable "environment" {
  type        = string
  description = "Environment name (e.g. dev, staging, prod). Used in resource display names and tags."
}

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where the cloudflared instance and NSG will be created."
}

variable "vcn_id" {
  type        = string
  description = "OCID of the VCN where the NSG will be created."
}

variable "subnet_id" {
  type        = string
  description = "OCID of the subnet to attach the instance VNIC to. Must reach Cloudflare's edge on TCP/UDP 7844 outbound."
}

variable "ssh_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed to SSH into the instance (e.g. home IP, VCN CIDR). Empty list disables the SSH ingress rule."
  default     = []
}

variable "vault_management_endpoint" {
  type        = string
  description = "KMS vault management endpoint used to create the SSH key encryption key."
}

variable "vault_id" {
  type        = string
  description = "OCID of the KMS vault where the SSH private key secret is stored."
}

variable "use_defined_tags" {
  type        = bool
  default     = false
  description = "When true, apply the common governance tags as OCI defined tags under the `tag_namespace` namespace instead of freeform tags. The same keys/values are used either way."
}

variable "tag_namespace" {
  type        = string
  default     = "governance"
  description = "Name of the governance tag namespace created by the tagging module. Used when use_defined_tags is true."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
