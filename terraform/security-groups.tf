# Control Server Security Group
resource "aws_security_group" "control" {
  name        = "${local.name_prefix}-control-sg"
  description = "Security group for control server"
  vpc_id      = aws_vpc.main.id

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-control-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "control_ssh" {
  security_group_id = aws_security_group.control.id
  description       = "SSH access from admin CIDR"
  cidr_ipv4         = var.admin_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "control_http" {
  security_group_id = aws_security_group.control.id
  description       = "Public HTTP traffic to Nginx load balancer"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "control_grafana" {
  security_group_id = aws_security_group.control.id
  description       = "Grafana dashboard access from admin CIDR"
  cidr_ipv4         = var.admin_cidr
  from_port         = 3000
  to_port           = 3000
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "control_prometheus" {
  security_group_id = aws_security_group.control.id
  description       = "Prometheus UI access from admin CIDR"
  cidr_ipv4         = var.admin_cidr
  from_port         = 9090
  to_port           = 9090
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "control_alertmanager" {
  count             = var.enable_alertmanager ? 1 : 0
  security_group_id = aws_security_group.control.id
  description       = "Alertmanager UI access from admin CIDR"
  cidr_ipv4         = var.admin_cidr
  from_port         = 9093
  to_port           = 9093
  ip_protocol       = "tcp"
}

# Application Server Security Group
resource "aws_security_group" "app" {
  name        = "${local.name_prefix}-app-sg"
  description = "Security group for application servers"
  vpc_id      = aws_vpc.main.id

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-app-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "app_ssh" {
  security_group_id            = aws_security_group.app.id
  description                  = "SSH from control server only"
  referenced_security_group_id = aws_security_group.control.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_port" {
  security_group_id            = aws_security_group.app.id
  description                  = "Flask application traffic from control Nginx proxy"
  referenced_security_group_id = aws_security_group.control.id
  from_port                    = 8000
  to_port                      = 8000
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_cadvisor" {
  security_group_id            = aws_security_group.app.id
  description                  = "cAdvisor metrics scrape from control Prometheus"
  referenced_security_group_id = aws_security_group.control.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_node_exporter" {
  security_group_id            = aws_security_group.app.id
  description                  = "Node Exporter metrics scrape from control Prometheus"
  referenced_security_group_id = aws_security_group.control.id
  from_port                    = 9100
  to_port                      = 9100
  ip_protocol                  = "tcp"
}
