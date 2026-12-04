
# Infrastructure Monitoring & Automation

A DevOps project that provisions and configures AWS infrastructure, deploys a Flask application behind Nginx load balancing, and monitors infrastructure and containers using Prometheus and Grafana.

## Project Overview

This project demonstrates an infrastructure monitoring workflow using Terraform, Ansible, Docker, Prometheus, and Grafana.

The application runs on two application servers behind an Nginx load balancer. Prometheus collects metrics from the monitored targets, while Grafana provides dashboards and alerting. Grafana is configured to send alert notifications through Gmail SMTP.

## Key Features

- **Infrastructure as Code:** AWS infrastructure provisioned using Terraform.
- **Configuration Management:** Ansible used to configure and deploy services.
- **Application Deployment:** Flask application deployed on two application servers.
- **Load Balancing:** Nginx distributes incoming application traffic.
- **Metrics Collection:** Prometheus collects infrastructure and container metrics.
- **Monitoring Dashboards:** Grafana visualizes CPU, memory, and target health.
- **Alerting:** Configured alerts for unavailable targets and high CPU usage.
- **Email Notifications:** Grafana sends alert notifications through Gmail SMTP.

## Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure provisioning |
| Ansible | Server configuration and deployment |
| Docker | Containerized services |
| Flask | Application |
| Nginx | Application load balancing |
| Prometheus | Metrics collection and monitoring |
| Node Exporter | Host-level metrics |
| cAdvisor | Container metrics |
| Grafana | Dashboards and alerting |
| Gmail SMTP | Alert email delivery |

## Architecture

```text
                         Users
                           |
                        Internet
                           |
                       Nginx :80
                     (Control Node)
                      /          \
               App Server 1    App Server 2
                 Flask :8000     Flask :8000
                      |              |
                Node Exporter   Node Exporter
                   :9100           :9100
                cAdvisor         cAdvisor
                   :8080           :8080
                      \              /
                       Prometheus :9090
                     (Control Node)
                            |
                       Grafana :3000
                     (Control Node)
                            |
                        Gmail SMTP
                  (Alert Notifications)
```

## Monitoring and Alerting

### Metrics and Dashboards

- **Container CPU Usage**
- **Memory Usage (%)**
- **Target Health**

Prometheus is used as the metrics source for Grafana dashboards.

### Configured Alert Rules

| Alert | Condition |
|---|---|
| Prometheus Target Down | A monitored target becomes unavailable |
| High CPU Usage | CPU usage exceeds 80% for 5 minutes |

### Email Notifications

Grafana is configured to send alert notifications through Gmail SMTP. A test notification was sent successfully and received.

## Screenshots

### Prometheus Targets

![Prometheus Targets](docs/screenshots/prometheus-targets.png)

### Grafana Dashboard

![Grafana Dashboard 1](docs/screenshots/grafana-1.png)

![Grafana Dashboard 2](docs/screenshots/grafana-2.png)

![Grafana Dashboard 3](docs/screenshots/grafana-3.png)

## Multi-Workspace & Cost-Optimization Architecture

Terraform supports isolated `dev`, `staging`, and `prod` environments using S3 remote state (`use_lockfile = true`, AES-256 encryption, `workspace_key_prefix = "workspaces"`) with automatic environment sizing in [terraform/main.tf](terraform/main.tf):

| Workspace | VPC CIDR | Control Node | App Nodes | Disks (`gp3`) | Purchasing |
|---|---|---|---|---|---|
| `dev` | `10.0.0.0/16` | 1× `t4g.micro` | 1× `t4g.nano` | 10 GB / 8 GB | Spot |
| `staging` | `10.1.0.0/16` | 1× `t4g.micro` | 2× `t4g.micro` | 12 GB / 10 GB | Spot |
| `prod` | `10.2.0.0/16` | 1× `t4g.small` | 2× `t4g.micro` | 20 GB / 12 GB | On-Demand |

* **Compute & Storage Efficiency:** Defaults to AWS Graviton (`arm64`), `standard` CPU credits in non-prod, S3 noncurrent version expiration (`30 days`), Prometheus TSDB retention (`15d` / `2GB`), Docker log rotation (`10m` × `3`), and a multi-stage `python:3.12-alpine` non-root Flask container.
* **Dynamic Ansible Configs:** Nginx upstreams and Prometheus scrape targets are rendered from Ansible inventory (`groups['app_servers']`), and Grafana datasources + Prometheus alert rules are provisioned as code.

## Quick Deployment Guide

```bash
# 1. Bootstrap remote S3 state bucket (one-time)
terraform -chdir=terraform/bootstrap init
terraform -chdir=terraform/bootstrap apply

# 2. Configure variables and select workspace (dev / staging / prod)
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init -migrate-state
terraform -chdir=terraform workspace new dev   # or: select dev
terraform -chdir=terraform apply

# 3. Generate dynamic Ansible inventory and deploy stack
terraform -chdir=terraform output -raw ansible_inventory > ansible/inventory/hosts.ini
export GRAFANA_ADMIN_PASSWORD="StrongPasswordHere"
export GRAFANA_SMTP_USER="your-email@gmail.com"
export GRAFANA_SMTP_PASSWORD="your-gmail-app-password"
ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook ansible/playbooks/setup-servers.yml
```

## Accessing the Monitoring Services

Replace `<control-node-public-ip>` with the public IP address of your control node.

| Service | URL |
|---|---|
| Prometheus | `http://<control-node-public-ip>:9090` |
| Grafana | `http://<control-node-public-ip>:3000` |

**Security note:** Restrict access to monitoring ports to your own IP address. Avoid exposing monitoring dashboards publicly.

## Project Structure

```text
project-2-infrastructure-monitoring/
├── docs/
│   └── screenshots/
│       ├── prometheus-targets.png
│       ├── grafana-1.png
│       ├── grafana-2.png
│       └── grafana-3.png
├── README.md
└── ...
```

*The remaining files and directories are omitted from this overview.*

## What I Learned

- Provisioning AWS infrastructure using Terraform.
- Configuring and deploying services with Ansible.
- Deploying an application across multiple servers.
- Using Nginx as a load balancer.
- Collecting host and container metrics with Prometheus exporters.
- Building Grafana dashboards and configuring alert rules.
- Setting up email notifications for monitoring alerts.

## Future Improvements

- Add a visual diagram of the Terraform-provisioned AWS infrastructure.
- Add a GitHub Actions CI/CD workflow for `terraform fmt`/`validate`, Trivy image scanning, and automated rollouts.
- Add a repeatable test for service recovery and alert delivery.

---

**Author:** Satyajeet Zende  
**Repository:** [Infrastructure_automation](https://github.com/satya6408/Infrastructure_automation)

