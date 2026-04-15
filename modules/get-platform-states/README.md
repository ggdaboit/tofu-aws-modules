# get-platform-states

Reads Terraform remote state files from an S3 backend for a given platform deployment. Provides a single entry point to access outputs from multiple infrastructure layers (VPC, EKS, K8s addons, regional resources) without hardcoding state keys in each consumer module.

## How it works

The module constructs S3 state file keys based on the `aws_account_id`, `platform_prefix`, and the repository path convention (`github.com/ggdaboit/tofu-aws-eks-platform`). It exposes each layer's outputs as a separate output:

| Output | State layer | Description |
|--------|-------------|-------------|
| `vpc` | `environments/vpc/` | VPC, subnets, route tables, NAT gateways |
| `eks` | `environments/eks/` | EKS cluster, node groups, OIDC provider |
| `k8s_addons` | `environments/k8s-addons/` | Kubernetes add-ons (ingress, cert-manager, etc.) |
| `regional` | `environments/regional/` | Regional shared resources (Route53, S3, IAM, etc.) |
| `s3_backend` | — | The S3 backend configuration (bucket + region) for reuse |

The `regional` state uses a hash-based prefix (`platform-<hash>`) derived from `aws_account_id` and `aws_region` to ensure uniqueness per region.

## Usage

```hcl
module "platform_states" {
  source = "git::https://github.com/ggdaboit/tofu-aws-modules.git//modules/get-platform-states?ref=main"

  s3_bucket       = "my-terraform-state-bucket"
  aws_account_id  = "123456789012"
  aws_region      = "us-east-1"
  platform_prefix = "platform-dev"
}

# Access outputs from each layer
locals {
  vpc_id     = module.platform_states.vpc.vpc_id
  cluster_id = module.platform_states.eks.cluster_id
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
| <a name="provider_terraform"></a> [terraform](#provider\_terraform) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [terraform_remote_state.eks](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/data-sources/remote_state) | data source |
| [terraform_remote_state.k8s_addons](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/data-sources/remote_state) | data source |
| [terraform_remote_state.regional](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/data-sources/remote_state) | data source |
| [terraform_remote_state.vpc](https://registry.terraform.io/providers/hashicorp/terraform/latest/docs/data-sources/remote_state) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_account_id"></a> [aws\_account\_id](#input\_aws\_account\_id) | The AWS account ID. | `string` | n/a | yes |
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | The region of the S3 bucket to read Terraform state from. | `string` | n/a | yes |
| <a name="input_platform_prefix"></a> [platform\_prefix](#input\_platform\_prefix) | The environment prefix used to identify the platform deployment. e.g: platform-dev | `string` | `""` | no |
| <a name="input_s3_bucket"></a> [s3\_bucket](#input\_s3\_bucket) | The name of the S3 bucket to read Terraform state from. | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_eks"></a> [eks](#output\_eks) | n/a |
| <a name="output_k8s_addons"></a> [k8s\_addons](#output\_k8s\_addons) | n/a |
| <a name="output_regional"></a> [regional](#output\_regional) | n/a |
| <a name="output_s3_backend"></a> [s3\_backend](#output\_s3\_backend) | n/a |
| <a name="output_vpc"></a> [vpc](#output\_vpc) | n/a |
<!-- END_TF_DOCS -->