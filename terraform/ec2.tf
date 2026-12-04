# Latest Ubuntu 24.04 LTS AMI matching selected architecture (arm64 Graviton or amd64)
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/${var.instance_architecture}/hvm/ebs-gp3/ami-id"
}

# Control Server (Nginx, Prometheus, Grafana)
resource "aws_instance" "control" {
  ami                         = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type               = local.env_cfg.control_type
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.control.id]
  key_name                    = var.key_name
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  associate_public_ip_address = true
  ebs_optimized               = true

  credit_specification {
    cpu_credits = local.env_cfg.cpu_credits
  }

  dynamic "instance_market_options" {
    for_each = local.use_spot ? [1] : []
    content {
      market_type = "spot"
      spot_options {
        spot_instance_type = "one-time"
      }
    }
  }

  root_block_device {
    volume_size           = local.env_cfg.control_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  tags = {
    Name = "${local.name_prefix}-control-server"
    Role = "control"
  }
}

# Application Servers (Flask + Node Exporter + cAdvisor)
resource "aws_instance" "app" {
  count = local.app_count

  ami                         = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type               = local.env_cfg.app_type
  subnet_id                   = element([aws_subnet.public_a.id, aws_subnet.public_b.id], count.index)
  vpc_security_group_ids      = [aws_security_group.app.id]
  key_name                    = var.key_name
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  associate_public_ip_address = true
  ebs_optimized               = true

  credit_specification {
    cpu_credits = local.env_cfg.cpu_credits
  }

  dynamic "instance_market_options" {
    for_each = local.use_spot ? [1] : []
    content {
      market_type = "spot"
      spot_options {
        spot_instance_type = "one-time"
      }
    }
  }

  root_block_device {
    volume_size           = local.env_cfg.app_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  tags = {
    Name = "${local.name_prefix}-app-server-${count.index + 1}"
    Role = "application"
  }
}
