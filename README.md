## Monitoring and Alerting

### Monitoring Stack
- **Prometheus:** Collects metrics from the infrastructure.
- **Node Exporter:** Exposes host-level metrics from the application servers.
- **cAdvisor:** Exposes container metrics.
- **Grafana:** Visualizes metrics and manages alert rules.

### Alert Rules
- **Prometheus Target Down:** Alerts when a monitored target is down.
- **High CPU Usage:** Alerts when CPU usage exceeds 80% for 5 minutes.

### Email Notifications
Grafana is configured to send alert notifications through Gmail SMTP.
A test notification was sent successfully and received.

### Access
- Prometheus: `http://<control-node-public-ip>:9090`
- Grafana: `http://<control-node-public-ip>:3000`

> Restrict access to monitoring ports to your own IP address.
## Architecture

```text
                         Internet
                            |
                      Nginx :80
                    (Control Node)
                      /         \
                 App1 :8000   App2 :8000
                    |             |
               Node Exporter  Node Exporter
                 :9100           :9100
               cAdvisor         cAdvisor
                 :8080           :8080
                    \             /
                     Prometheus :9090
                    (Control Node)
                            |
                      Grafana :3000
                    (Control Node)
                            |
                      Gmail SMTP
                   (Alert notifications)

## Screenshots

### Prometheus Targets
![Prometheus Targets](docs/screenshots/prometheus-targets.png)

### Grafana Dashboard
![Grafana Dashboard 1](docs/screenshots/grafana-1.png)

![Grafana Dashboard 2](docs/screenshots/grafana-2.png)

![Grafana Dashboard 3](docs/screenshots/grafana-3.png)
