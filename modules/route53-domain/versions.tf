terraform {
  required_version = "~> 1.11"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      configuration_aliases = [
        aws.network_route53_role
      ]
    }
  }
}
