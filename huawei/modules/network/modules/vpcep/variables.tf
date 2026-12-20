# ------------------------------------------------------------------
# Network / VPC Endpoints module: inputs
# ------------------------------------------------------------------

variable "vpc_id" {
  description = "ID of the VPC where the endpoints will be created."
  type        = string
}

variable "subnet_ids" {
  description = "Map of subnet names to subnet IDs."
  type        = map(string)
}

variable "environment" {
  description = "Name of the environment (e.g., prod, dev, test). Used to construct resource names and tags."
  type        = string
}

variable "common_tags" {
  type        = map(string)
  description = "Tags applied to every endpoint. Each merges in its own Name tag."
  default     = {}
}

variable "required_services" {
  description = "VPCEP services that must resolve before Terraform can proceed. Other supported services are created when available."
  type        = set(string)
  default     = ["swr"]

  validation {
    condition     = length(setsubtract(var.required_services, toset(["swr", "dns"]))) == 0
    error_message = "required_services supports only swr and dns. OBS uses the hard-coded regional gateway service ID."
  }
}

variable "subnet_name" {
  type        = string
  default     = "devops-subnet"
  description = "Subnet (a key of subnet_ids) the interface endpoints are placed in."
}

variable "obs_gateway_service_id" {
  type        = string
  default     = "e3f8c008-090c-45a0-b6e1-220ce89093ff"
  description = "Regional OBS gateway VPC endpoint service ID. The default is for af-north-1."
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
