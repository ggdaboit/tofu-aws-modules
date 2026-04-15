output "vpc" {
  value = data.terraform_remote_state.vpc.outputs
}

output "eks" {
  value = data.terraform_remote_state.eks.outputs
}

output "k8s_addons" {
  value = data.terraform_remote_state.k8s_addons.outputs
}

output "regional" {
  value = data.terraform_remote_state.regional.outputs
}

output "s3_backend" {
  value = local.bucket_base_config
}