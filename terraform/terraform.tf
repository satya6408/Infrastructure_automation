terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket               = "project-2-infra-state-465861110952"
    key                  = "project-2/terraform.tfstate"
    workspace_key_prefix = "workspaces"
    region               = "ap-southeast-1"
    encrypt              = true
    use_lockfile         = true
  }
}
