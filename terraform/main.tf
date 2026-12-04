locals {
  env         = terraform.workspace == "default" ? var.environment : terraform.workspace
  name_prefix = "${var.project_name}-${local.env}"
  is_arm      = var.instance_architecture == "arm64"

  # Workspace-aware sizing and cost-control defaults.
  # Non-prod workspaces default to Spot + single app node + smaller gp3 disks + standard CPU credits.
  env_defaults = {
    dev = {
      vpc_cidr            = "10.0.0.0/16"
      control_type        = local.is_arm ? "t4g.micro" : "t3.micro"
      app_type            = local.is_arm ? "t4g.nano" : "t3.micro"
      app_count           = 1
      control_volume_size = 10
      app_volume_size     = 8
      use_spot            = true
      cpu_credits         = "standard"
    }
    staging = {
      vpc_cidr            = "10.1.0.0/16"
      control_type        = local.is_arm ? "t4g.micro" : "t3.micro"
      app_type            = local.is_arm ? "t4g.micro" : "t3.micro"
      app_count           = 2
      control_volume_size = 12
      app_volume_size     = 10
      use_spot            = true
      cpu_credits         = "standard"
    }
    prod = {
      vpc_cidr            = "10.2.0.0/16"
      control_type        = local.is_arm ? "t4g.small" : "t3.small"
      app_type            = local.is_arm ? "t4g.micro" : "t3.micro"
      app_count           = 2
      control_volume_size = 20
      app_volume_size     = 12
      use_spot            = false
      cpu_credits         = "unlimited"
    }
  }

  # Custom workspaces (e.g. feature branches) fall back to the low-cost dev profile.
  env_cfg      = lookup(local.env_defaults, local.env, local.env_defaults["dev"])
  vpc_cidr     = local.env_cfg.vpc_cidr
  use_spot     = coalesce(var.use_spot_instances, local.env_cfg.use_spot)
  app_count    = coalesce(var.app_instance_count, local.env_cfg.app_count)
  subnet_cidrs = [cidrsubnet(local.vpc_cidr, 8, 1), cidrsubnet(local.vpc_cidr, 8, 2)]
}
