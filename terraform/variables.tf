variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-southeast-1"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
variable "admin_cidr" {
  description = "Your public IP address for secure SSH and management access"
  type        = string
}
