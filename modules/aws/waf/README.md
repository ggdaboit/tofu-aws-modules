<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_wafv2_web_acl.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cloudwatch_metrics_enabled"></a> [cloudwatch\_metrics\_enabled](#input\_cloudwatch\_metrics\_enabled) | Enable CloudWatch metrics | `bool` | `false` | no |
| <a name="input_create_waf_acl"></a> [create\_waf\_acl](#input\_create\_waf\_acl) | Whether to create this resource or not? | `bool` | `false` | no |
| <a name="input_rules"></a> [rules](#input\_rules) | List of managed WAF rules | <pre>list(object({<br/>    name            = string<br/>    priority        = number<br/>    vendor_name     = string<br/>    rule_group_name = string<br/>    metric_name     = string<br/>    scope_down_statement = optional(object({<br/>      search_string         = string<br/>      positional_constraint = string<br/>    }))<br/>    rule_action_overrides = optional(list(object({<br/>      name   = string<br/>      action = string # allow or block<br/>    })), [])<br/>  }))</pre> | n/a | yes |
| <a name="input_sampled_requests_enabled"></a> [sampled\_requests\_enabled](#input\_sampled\_requests\_enabled) | Enable sampled requests | `bool` | `false` | no |
| <a name="input_waf_acl_description"></a> [waf\_acl\_description](#input\_waf\_acl\_description) | Description of the WAF ACL | `string` | `"WAF ACL to protect public applications"` | no |
| <a name="input_waf_acl_metric_name"></a> [waf\_acl\_metric\_name](#input\_waf\_acl\_metric\_name) | Name of the metric in CloudWatch | `string` | `"waf-acl-cloudwatch-logs"` | no |
| <a name="input_waf_acl_name"></a> [waf\_acl\_name](#input\_waf\_acl\_name) | Name of the WAF ACL | `string` | `"WAF-To-Public-Website"` | no |
| <a name="input_waf_acl_scope"></a> [waf\_acl\_scope](#input\_waf\_acl\_scope) | Scope of the WAF ACL (REGIONAL or CLOUDFRONT) | `string` | `"REGIONAL"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_waf_acl_arn"></a> [waf\_acl\_arn](#output\_waf\_acl\_arn) | The ARN of the WAF ACL |
| <a name="output_waf_acl_id"></a> [waf\_acl\_id](#output\_waf\_acl\_id) | The ID of the WAF ACL |
<!-- END_TF_DOCS -->