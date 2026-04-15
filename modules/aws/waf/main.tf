resource "aws_wafv2_web_acl" "this" {
  count       = var.create_waf_acl ? 1 : 0
  name        = var.waf_acl_name
  description = var.waf_acl_description
  scope       = var.waf_acl_scope

  default_action {
    allow {}
  }

  visibility_config {
    cloudwatch_metrics_enabled = var.cloudwatch_metrics_enabled
    metric_name                = var.waf_acl_metric_name
    sampled_requests_enabled   = var.sampled_requests_enabled
  }

  dynamic "rule" {
    for_each = var.rules
    content {
      name     = rule.value.name
      priority = rule.value.priority

      statement {
        managed_rule_group_statement {
          vendor_name = rule.value.vendor_name
          name        = rule.value.rule_group_name

          dynamic "scope_down_statement" {
            for_each = lookup(rule.value, "scope_down_statement", null) != null ? [rule.value.scope_down_statement] : []
            content {
              not_statement {
                statement {
                  byte_match_statement {
                    search_string         = scope_down_statement.value.search_string
                    positional_constraint = scope_down_statement.value.positional_constraint

                    field_to_match {
                      uri_path {}
                    }

                    text_transformation {
                      priority = 0
                      type     = "NONE"
                    }
                  }
                }
              }
            }
          }

          dynamic "rule_action_override" {
            for_each = lookup(rule.value, "rule_action_overrides", [])
            content {
              name = rule_action_override.value.name
              action_to_use {
                dynamic "allow" {
                  for_each = rule_action_override.value.action == "allow" ? [1] : []
                  content {}
                }
                dynamic "block" {
                  for_each = rule_action_override.value.action == "block" ? [1] : []
                  content {}
                }
              }
            }
          }
        }
      }

      override_action {
        none {}
      }

      visibility_config {
        cloudwatch_metrics_enabled = var.cloudwatch_metrics_enabled
        metric_name                = rule.value.metric_name
        sampled_requests_enabled   = var.sampled_requests_enabled
      }
    }
  }
}