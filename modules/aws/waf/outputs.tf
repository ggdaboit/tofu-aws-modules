output "waf_acl_arn" {
  description = "The ARN of the WAF ACL"
  value       = try(aws_wafv2_web_acl.this[0].arn, null)
}

output "waf_acl_id" {
  description = "The ID of the WAF ACL"
  value       = try(aws_wafv2_web_acl.this[0].id, null)
}