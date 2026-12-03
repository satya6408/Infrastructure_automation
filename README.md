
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

- Add a documented end-to-end deployment guide.
- Add a visual diagram of the Terraform-provisioned AWS infrastructure.
- Add a repeatable test for service recovery and alert delivery.
- Improve monitoring access security and document the network rules.

---

**Author:** Satyajeet Zende  
**Repository:** [Infrastructure_automation](https://github.com/satya6408/Infrastructure_automation)

