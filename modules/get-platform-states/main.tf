locals {
  regional_state_prefix = "platform-${substr(sha256("${var.aws_account_id}-${var.aws_region}"), 0, 7)}"
  bucket_base_config = {
    bucket = var.s3_bucket
    region = var.aws_region
  }
}

data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = merge(local.bucket_base_config, {
    key = "${var.aws_account_id}/github.com/ggdaboit/tofu-aws-eks-platform/environments/vpc/${var.platform_prefix}.tfstate"
  })
}

data "terraform_remote_state" "eks" {
  backend = "s3"
  config = merge(local.bucket_base_config, {
    key = "${var.aws_account_id}/github.com/ggdaboit/tofu-aws-eks-platform/environments/eks/${var.platform_prefix}.tfstate"
  })
}

data "terraform_remote_state" "k8s_addons" {
  backend = "s3"
  config = merge(local.bucket_base_config, {
    key = "${var.aws_account_id}/github.com/ggdaboit/tofu-aws-eks-platform/environments/k8s-addons/${var.platform_prefix}.tfstate"
  })
}

data "terraform_remote_state" "regional" {
  backend = "s3"
  config = merge(local.bucket_base_config, {
    key = "${var.aws_account_id}/github.com/ggdaboit/tofu-aws-eks-platform/environments/regional/${local.regional_state_prefix}.tfstate"
  })
}
