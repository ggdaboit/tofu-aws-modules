variable "create_waf_acl" {
  description = "Whether to create this resource or not?"
  type        = bool
  default     = false
}

variable "waf_acl_name" {
  description = "Name of the WAF ACL"
  type        = string
  default     = "WAF-To-Public-Website"
}

variable "waf_acl_description" {
  description = "Description of the WAF ACL"
  type        = string
  default     = "WAF ACL to protect public applications"
}

variable "waf_acl_scope" {
  description = "Scope of the WAF ACL (REGIONAL or CLOUDFRONT)"
  type        = string
  default     = "REGIONAL"
}

variable "waf_acl_metric_name" {
  description = "Name of the metric in CloudWatch"
  type        = string
  default     = "waf-acl-cloudwatch-logs"
}

variable "cloudwatch_metrics_enabled" {
  description = "Enable CloudWatch metrics"
  type        = bool
  default     = false
}

variable "sampled_requests_enabled" {
  description = "Enable sampled requests"
  type        = bool
  default     = false
}

variable "rules" {
  description = "List of managed WAF rules"
  type = list(object({
    name            = string
    priority        = number
    vendor_name     = string
    rule_group_name = string
    metric_name     = string
    scope_down_statement = optional(object({
      search_string         = string
      positional_constraint = string
    }))
    rule_action_overrides = optional(list(object({
      name   = string
      action = string # allow or block
    })), [])
  }))
}