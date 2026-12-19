# ------------------------------------------------------------------
# Network / Route Tables module: inputs
# ------------------------------------------------------------------

variable "compartment_id" {
  type        = string
  description = "Compartment OCID where the route tables are created."
}

variable "vcn_id" {
  type        = string
  description = "VCN OCID to attach the route tables to."
}


variable "route_tables" {
  type = map(object({
    rules = list(object({
      description       = optional(string, null)
      destination       = string
      destination_type  = string
      network_entity_id = string
    }))
  }))
  description = "Map of route tables to create. Key is the route table name (e.g. \"public\"/\"private\"), used to build the display_name \"<key>-routeTable\"."
  default     = {}
}
variable "defined_tags" {
  type        = map(string)
  description = "Defined tags applied to this module's resources (namespace.key => value). Empty by default."
  default     = {}
}
