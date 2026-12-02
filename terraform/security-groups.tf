# Control Server Security Group
resource "aws_security_group" "control" {
  name        = "project-2-control-sg"
  description = "Security group for control server"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "project-2-control-sg"
  }
}

# SSH access to control server
resource "aws_vpc_security_group_ingress_rule" "control_ssh" {
  security_group_id = aws_security_group.control.id
  cidr_ipv4         = var.admin_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

# HTTP access
resource "aws_vpc_security_group_ingress_rule" "control_http" {
  security_group_id = aws_security_group.control.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# Jenkins access
resource "aws_vpc_security_group_ingress_rule" "control_jenkins" {
  security_group_id = aws_security_group.control.id
  cidr_ipv4         = var.admin_cidr
  from_port         = 8080
  to_port           = 8080
  ip_protocol       = "tcp"
}

# Grafana access
resource "aws_vpc_security_group_ingress_rule" "control_grafana" {
  security_group_id = aws_security_group.control.id
  cidr_ipv4         = var.admin_cidr
  from_port         = 3000
  to_port           = 3000
  ip_protocol       = "tcp"
}

# Prometheus access
resource "aws_vpc_security_group_ingress_rule" "control_prometheus" {
  security_group_id = aws_security_group.control.id
  cidr_ipv4         = var.admin_cidr
  from_port         = 9090
  to_port           = 9090
  ip_protocol       = "tcp"
}

# Application Server Security Group
resource "aws_security_group" "app" {
  name        = "project-2-app-sg"
  description = "Security group for application servers"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "project-2-app-sg"
  }
}

# SSH from control server only
resource "aws_vpc_security_group_ingress_rule" "app_ssh" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.control.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

# Application traffic from control server
resource "aws_vpc_security_group_ingress_rule" "app_port" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.control.id
  from_port                    = 8000
  to_port                      = 8000
  ip_protocol                  = "tcp"
}

# cAdvisor monitoring
resource "aws_vpc_security_group_ingress_rule" "app_cadvisor" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.control.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

# Node Exporter monitoring
resource "aws_vpc_security_group_ingress_rule" "app_node_exporter" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.control.id
  from_port                    = 9100
  to_port                      = 9100
  ip_protocol                  = "tcp"
}
# Alertmanager access
resource "aws_vpc_security_group_ingress_rule" "control_alertmanager" {
  security_group_id = aws_security_group.control.id
  cidr_ipv4         = var.admin_cidr
  from_port         = 9093
  to_port           = 9093
  ip_protocol       = "tcp"
}
