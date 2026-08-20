# Terraform fixture with variables for tfvars testing

terraform {
  required_version = ">= 1.0"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "test"
}

resource "null_resource" "example" {
  triggers = {
    env = var.environment
  }
}
