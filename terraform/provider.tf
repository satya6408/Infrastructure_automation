provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = local.env
      Workspace   = terraform.workspace
      ManagedBy   = "Terraform"
    }
  }
}
