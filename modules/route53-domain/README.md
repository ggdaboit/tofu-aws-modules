# route53-domain

Creates delegated Route53 hosted zones (public and/or private) for subdomains under a root domain that lives in a separate AWS account.

## How it works

This module follows a **multi-account DNS delegation** pattern:

1. A **domain account** owns the parent hosted zone (e.g., `example.com`).
2. The **workload account** (where this module runs) creates child hosted zones for each subdomain (e.g., `my-app.example.com`).
3. The module assumes a role in the domain account (`aws.network_route53_role` provider alias) to create NS delegation records pointing back to the child zones.

This gives each workload account full control over its own DNS subdomains while keeping the root domain centrally managed.

### Public zones

For each subdomain in `subdomains`, the module:
- Creates a **public hosted zone** in the workload account (e.g., `my-app.example.com`)
- Creates **NS records** in the parent zone (domain account) to delegate the subdomain
- Creates a **TXT record** in the parent zone to track which account owns the subdomain
- Provisions an **ACM wildcard certificate** (`*.my-app.example.com`) with automatic DNS validation
- Includes **domain takeover protection**: detects if NS/A records already exist for the subdomain in the parent zone and blocks creation unless `intentional_domain_takeover = true`

### Private zones

For each subdomain in `subdomains`, the module:
- Creates a **VPC-associated private hosted zone** with an `internal.` prefix (e.g., `internal.my-app.example.com`)
- The zone is only resolvable from within the specified VPC

## Scenarios

The module supports three scenarios controlled by `enable_public_zones` and `enable_private_zones`:

| Scenario | `enable_public_zones` | `enable_private_zones` | `vpc_id` required | Zones created (example) |
|----------|-----------------------|------------------------|-------------------|------------------------|
| Public only (default) | `true` | `false` | No | `my-app.example.com` |
| Private only | `false` | `true` | **Yes** | `internal.my-app.example.com` |
| Hybrid (both) | `true` | `true` | **Yes** | Both of the above |

## Usage

### Provider Configuration

The caller must configure an `aws.network_route53_role` provider alias that assumes a role in the domain account. This provider is used to create NS/TXT delegation records in the parent hosted zone.

```hcl
provider "aws" {
  alias = "network_route53_role"

  assume_role {
    role_arn     = "arn:aws:iam::${var.domain_account_id}:role/${var.domain_account_role_name}"
    session_name = "route53-dns-manager-${var.aws_account_id}"
    tags = {
      account_id = var.aws_account_id
    }
  }
}
```

> **Note:** `aws_account_id` is a caller-level variable used in the provider configuration — it is not an input of this module.

### Module Call

```hcl
module "route53_domain" {
  source = "git::https://github.com/ggdaboit/tofu-aws-modules.git//modules/route53-domain?ref=main"

  domain_account_id        = var.domain_account_id
  domain_account_role_name = var.domain_account_role_name
  domain_name              = var.domain_name
  subdomains               = ["my-app"]
  enable_private_zones     = var.enable_private_zones
  vpc_id                   = var.vpc_id

  providers = {
    aws                      = aws
    aws.network_route53_role = aws.network_route53_role
  }
}
```

### Outputs

```hcl
output "route53_domain" {
  value = module.route53_domain
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.11 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |
| <a name="provider_aws.network_route53_role"></a> [aws.network\_route53\_role](#provider\_aws.network\_route53\_role) | n/a |
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_acm_certificate.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_acm_certificate_validation.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation) | resource |
| [aws_route53_record.public_domain_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.public_ns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.public_txt](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_zone.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [aws_route53_zone.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [terraform_data.private_zone_vpc_validation](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [terraform_data.public_domain_conflict_validation](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [terraform_data.zone_mode_validation](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/resources/data) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_route53_records.existing_records](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_records) | data source |
| [aws_route53_zone.base_hosted_zone](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |
| [aws_route53_zone.current_account_zones](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |
| [aws_route53_zones.current_account_zones](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zones) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_domain_account_id"></a> [domain\_account\_id](#input\_domain\_account\_id) | The AWS account ID that owns the parent hosted zone for the domain. | `string` | n/a | yes |
| <a name="input_domain_account_role_name"></a> [domain\_account\_role\_name](#input\_domain\_account\_role\_name) | The name of the IAM role in the domain account to assume for managing DNS records. | `string` | `"route53-dns-manager"` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | The root domain name (e.g., 'example.com'). | `string` | n/a | yes |
| <a name="input_enable_private_zones"></a> [enable\_private\_zones](#input\_enable\_private\_zones) | Whether to create private hosted zones associated with a VPC. | `bool` | `false` | no |
| <a name="input_enable_public_zones"></a> [enable\_public\_zones](#input\_enable\_public\_zones) | Whether to create public hosted zones with NS delegation in the parent zone and ACM certificates. | `bool` | `true` | no |
| <a name="input_intentional_domain_takeover"></a> [intentional\_domain\_takeover](#input\_intentional\_domain\_takeover) | Explicitly allow taking over domains currently managed by other accounts. This will transfer DNS control and should only be used for legitimate migrations. Use with extreme caution. | `bool` | `false` | no |
| <a name="input_subdomains"></a> [subdomains](#input\_subdomains) | Set of subdomain names to create under domain\_name. For public zones, each creates a hosted zone with NS delegation and an ACM wildcard certificate. For private zones, each creates a VPC-associated zone with 'internal.' prefix. Example: ["my-app"] creates my-app.example.com (public) and internal.my-app.example.com (private). | `set(string)` | `[]` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The VPC ID to associate with private hosted zones. Required when enable\_private\_zones is true. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_network_route53_role_arn"></a> [network\_route53\_role\_arn](#output\_network\_route53\_role\_arn) | The ARN of the IAM role in the domain account used for DNS management. |
| <a name="output_private_zones"></a> [private\_zones](#output\_private\_zones) | Private hosted zones keyed by subdomain name. Each contains subdomain, zone\_id, and name\_servers. |
| <a name="output_public_zones"></a> [public\_zones](#output\_public\_zones) | Public hosted zones keyed by subdomain name. Each contains subdomain, zone\_id, name\_servers, and acm\_certificate\_arn. |
<!-- END_TF_DOCS -->
