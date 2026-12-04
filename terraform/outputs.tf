output "workspace" {
  description = "Active Terraform workspace"
  value       = terraform.workspace
}

output "environment" {
  description = "Resolved environment name"
  value       = local.env
}

output "vpc_id" {
  description = "Project VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_a_id" {
  description = "Public subnet A ID"
  value       = aws_subnet.public_a.id
}

output "public_subnet_b_id" {
  description = "Public subnet B ID"
  value       = aws_subnet.public_b.id
}

output "availability_zones" {
  description = "Selected availability zones"
  value       = data.aws_availability_zones.available.names
}

output "control_instance_id" {
  description = "Control server instance ID"
  value       = aws_instance.control.id
}

output "control_public_ip" {
  description = "Control server public IP"
  value       = aws_instance.control.public_ip
}

output "control_private_ip" {
  description = "Control server private IP"
  value       = aws_instance.control.private_ip
}

output "app_instance_ids" {
  description = "Application server instance IDs"
  value       = aws_instance.app[*].id
}

output "app_public_ips" {
  description = "Application server public IPs"
  value       = aws_instance.app[*].public_ip
}

output "app_private_ips" {
  description = "Application server private IPs"
  value       = aws_instance.app[*].private_ip
}

output "ansible_inventory" {
  description = "Generated Ansible INI inventory for the active workspace"
  value = join("\n", concat(
    [
      "[control_servers]",
      "control-node ansible_host=${aws_instance.control.public_ip}",
      "",
      "[app_servers]"
    ],
    [for idx, inst in aws_instance.app : "app${idx + 1} ansible_host=${inst.private_ip}"],
    [
      "",
      "[all:vars]",
      "ansible_user=ubuntu"
    ]
  ))
}
