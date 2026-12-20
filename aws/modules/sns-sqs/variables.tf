# ------------------------------------------------------------------
# SNS/SQS module: inputs
# ------------------------------------------------------------------

variable "name" {
  type        = string
  description = "Short name of the topic, e.g. \"orders\". Gives \"<base>-orders-sns\" and \"<base>-orders-sqs\"."
}

variable "environment" {
  type        = string
  description = "Environment name, e.g. staging or production."
}

variable "queues" {
  type        = list(string)
  default     = []
  description = "Queue names when use_multiple_queues is true. Each gets its own queue and DLQ subscribed to the topic."
}

variable "use_multiple_queues" {
  type        = bool
  default     = false
  description = "false: one queue. true: one queue per entry in var.queues."
}

variable "visibility_timeout_seconds" {
  type        = map(number)
  description = "Seconds before a hidden message becomes visible again. Key \"default\" is used for one queue or as fallback; other keys match var.queues. Empty map or no \"default\" uses 30."
  default     = {}
}

variable "max_receive_count" {
  type        = map(number)
  description = "Receives before a message moves to the DLQ. Key \"default\" is used for one queue or as fallback; other keys match var.queues. Empty map or no \"default\" uses 2."
  default     = {}
}

variable "filter_policies" {
  type = map(object({
    policy = string
    scope  = optional(string)
  }))
  description = "SNS filter policy per subscription. Key \"default\" is for one queue; with multiple queues, keys match var.queues (no fallback). policy is a JSON string. scope is \"MessageAttributes\" (AWS default when null) or \"MessageBody\". A queue with no key gets every message. Example: { default = { policy = jsonencode({ type = [\"CalculateLimitRequested\"] }), scope = \"MessageBody\" } }"
  default     = {}

  validation {
    condition     = alltrue([for f in values(var.filter_policies) : can(jsondecode(f.policy))])
    error_message = "Each filter_policies policy must be valid JSON. Use jsonencode()."
  }

  validation {
    condition     = alltrue([for f in values(var.filter_policies) : contains(["MessageAttributes", "MessageBody"], coalesce(f.scope, "MessageAttributes"))])
    error_message = "filter_policies scope must be \"MessageAttributes\" or \"MessageBody\"."
  }
}

variable "name_prefix" {
  type        = string
  default     = null
  description = "Optional prefix for resource names, e.g. \"acme\" gives \"acme-staging-...\". Use the same value in every module. Default: no prefix."
}
