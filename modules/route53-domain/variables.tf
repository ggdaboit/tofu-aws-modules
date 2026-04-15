variable "domain_account_id" {
  description = "The AWS account ID that owns the parent hosted zone for the domain."
  type        = string
}

variable "domain_account_role_name" {
  description = "The name of the IAM role in the domain account to assume for managing DNS records."
  type        = string
  default     = "route53-dns-manager"
}

variable "domain_name" {
  description = "The root domain name (e.g., 'example.com')."
  type        = string
}

variable "subdomains" {
  description = "Set of subdomain names to create under domain_name. For public zones, each creates a hosted zone with NS delegation and an ACM wildcard certificate. For private zones, each creates a VPC-associated zone with 'internal.' prefix. Example: [\"my-app\"] creates my-app.example.com (public) and internal.my-app.example.com (private)."
  type        = set(string)
  default     = []

  validation {
    condition     = alltrue([for s in var.subdomains : can(regex("^[^.]+$", trimspace(s)))])
    error_message = "Each subdomain must be a single label without dots (e.g., 'my-subdomain', not 'my-subdomain.example.com')."
  }
}

variable "intentional_domain_takeover" {
  description = "Explicitly allow taking over domains currently managed by other accounts. This will transfer DNS control and should only be used for legitimate migrations. Use with extreme caution."
  type        = bool
  default     = false
}

variable "enable_public_zones" {
  description = "Whether to create public hosted zones with NS delegation in the parent zone and ACM certificates."
  type        = bool
  default     = true
}

variable "enable_private_zones" {
  description = "Whether to create private hosted zones associated with a VPC."
  type        = bool
  default     = false
}

variable "vpc_id" {
  description = "The VPC ID to associate with private hosted zones. Required when enable_private_zones is true."
  type        = string
  default     = null
}
