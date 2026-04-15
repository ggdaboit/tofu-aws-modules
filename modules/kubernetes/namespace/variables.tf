variable "resource_prefix" {
  description = "Prefix that uniquely identifies the environment resources. Must be unique per AWS (sub) account."
  type        = string

  validation {
    condition     = length(var.resource_prefix) <= 15
    error_message = "The resource_prefix value must be at most 15 characters long."
  }

  validation {
    condition     = length(trimspace(var.resource_prefix)) > 0
    error_message = "resource_prefix must be a non-empty string."
  }
}

variable "app_name" {
  description = "Name of the application to be deployed (e.g., app). Must be at most 15 characters."
  type        = string

  validation {
    condition     = length(var.app_name) <= 15
    error_message = "The app_name value must be at most 15 characters long."
  }

  validation {
    condition     = length(trimspace(var.app_name)) > 0
    error_message = "app_name must be a non-empty string."
  }
}

variable "environment" {
  description = "Environment to be deployed (e.g., prod, test, homol). Must be at most 8 characters."
  type        = string

  validation {
    condition     = length(var.environment) <= 8
    error_message = "The environment value must be at most 8 characters long."
  }

  validation {
    condition     = length(trimspace(var.environment)) > 0
    error_message = "environment must be a non-empty string."
  }
}