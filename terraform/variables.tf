variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Project prefix used for resource naming and cost allocation tags"
  type        = string
  default     = "project-2"
}

variable "environment" {
  description = "Fallback environment name when using the default Terraform workspace"
  type        = string
  default     = "dev"
}

variable "admin_cidr" {
  description = "Admin public IP CIDR block for secure management access (e.g. 203.0.113.10/32)"
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0))
    error_message = "admin_cidr must be a valid IPv4 CIDR block (for example, 203.0.113.10/32)."
  }
}

variable "key_name" {
  description = "Optional EC2 SSH key pair name; leave null to rely on AWS SSM Session Manager"
  type        = string
  default     = null
}

variable "instance_architecture" {
  description = "CPU architecture for EC2 instances: arm64 (AWS Graviton t4g, ~20% cheaper) or amd64 (t3)"
  type        = string
  default     = "arm64"

  validation {
    condition     = contains(["arm64", "amd64"], var.instance_architecture)
    error_message = "instance_architecture must be either 'arm64' or 'amd64'."
  }
}

variable "use_spot_instances" {
  description = "Optional override to force Spot Instances on/off; defaults to true in dev/staging and false in prod"
  type        = bool
  default     = null
}

variable "app_instance_count" {
  description = "Optional override for number of application servers; defaults per workspace (dev=1, staging=2, prod=2)"
  type        = number
  default     = null

  validation {
    condition     = var.app_instance_count == null || (var.app_instance_count >= 1 && var.app_instance_count <= 6)
    error_message = "app_instance_count must be between 1 and 6 when specified."
  }
}

variable "enable_alertmanager" {
  description = "Open Alertmanager port 9093 to admin_cidr on the control node"
  type        = bool
  default     = false
}
