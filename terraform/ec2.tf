# Latest Ubuntu 24.04 LTS AMI
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# Control Server
resource "aws_instance" "control" {
  ami                         = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type               = "t3.small"
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.control.id]
  key_name                    = "terra-server-keypair"
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  associate_public_ip_address = true

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name        = "project-2-control-server"
    Environment = var.environment
    Role        = "control"
    ManagedBy   = "Terraform"
  }
}

# Two Application Servers
resource "aws_instance" "app" {
  count = 2

  ami           = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = "t3.micro"
  subnet_id = element(
    [aws_subnet.public_a.id, aws_subnet.public_b.id],
    count.index
  )
  vpc_security_group_ids      = [aws_security_group.app.id]
  key_name                    = "terra-server-keypair"
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  associate_public_ip_address = true

  root_block_device {
    volume_size           = 12
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name        = "project-2-app-server-${count.index + 1}"
    Environment = var.environment
    Role        = "application"
    ManagedBy   = "Terraform"
  }
}
