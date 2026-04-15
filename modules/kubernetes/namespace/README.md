# kubernetes/namespace

Creates a Kubernetes namespace with standardized naming and labels for application workloads.

The namespace name follows the pattern `{resource_prefix}-{app_name}-{environment}` and includes labels for product, environment, and customer identification.

## Usage

```hcl
module "app_namespace" {
  source = "git::https://github.com/ggdaboit/tofu-aws-modules.git//modules/kubernetes/namespace?ref=main"

  resource_prefix = "myproject"
  app_name        = "app"
  environment     = "dev"
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_kubernetes"></a> [kubernetes](#provider\_kubernetes) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [kubernetes_namespace_v1.app_namespace](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/namespace_v1) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_resource_prefix"></a> [resource\_prefix](#input\_resource\_prefix) | Prefix that uniquely identifies the environment resources. Must be unique per AWS (sub) account. | `string` | n/a | yes |
| <a name="input_app_name"></a> [app\_name](#input\_app\_name) | Name of the application to be deployed (e.g., app). Must be at most 15 characters. | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment to be deployed (e.g., prod, test, homol). Must be at most 8 characters. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_namespace_name"></a> [namespace\_name](#output\_namespace\_name) | The name of the created Kubernetes namespace. |
<!-- END_TF_DOCS -->