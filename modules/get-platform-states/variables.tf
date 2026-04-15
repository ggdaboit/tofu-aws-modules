variable "s3_bucket" {
  description = "The name of the S3 bucket to read Terraform state from."
  type        = string
  default     = ""
}

variable "aws_account_id" {
  description = "The AWS account ID."
  type        = string
}

variable "aws_region" {
  description = "The region of the S3 bucket to read Terraform state from."
  type        = string
}

variable "platform_prefix" {
  description = "The environment prefix used to identify the platform deployment. e.g: platform-dev"
  type        = string
  default     = ""
}
