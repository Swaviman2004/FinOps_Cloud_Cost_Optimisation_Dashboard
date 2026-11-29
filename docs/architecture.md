# Architecture

## Components

| Component | Role | Interface |
|---|---|---|
| Online Boutique | Sample 10-microservice workload that generates realistic usage | HTTP :8080 (frontend) |
| Kubelet / cAdvisor | Per-container CPU and memory usage | `/metrics`, scraped by Prometheus |
| kube-state-metrics | Kubernetes object state (requests, limits, labels) | `/metrics`, scraped by Prometheus |
| Prometheus | Scrapes and stores time-series metrics | HTTP :9090 (PromQL API) |
| OpenCost | Converts usage into dollar cost using AWS pricing | `/metrics` :9003, UI :9090 |
| Grafana | Dashboards (spend, trend, allocation vs usage) | HTTP :3000 |
| Python analytics (`analytics/`) | Cost analysis; anomaly detection and forecasting in CP2 | OpenCost REST API |

## Data flow (pull model)

1. Kubelet/cAdvisor and kube-state-metrics expose usage and object state over HTTP.
2. Prometheus **scrapes** them every 30 s. A `ServiceMonitor` (`k8s/servicemonitor-opencost.yaml`)
   tells Prometheus where OpenCost's metrics live.
3. OpenCost reads usage from Prometheus, applies AWS pricing, and exposes cost metrics
   (`node_total_hourly_cost`, `container_cpu_allocation`, ...) which Prometheus scrapes back.
4. Grafana **queries** Prometheus with PromQL whenever a dashboard loads.

Nothing pushes data. This is why a wrong `ServiceMonitor` port name silently produced no cost data.

## Deployment

- AWS EC2 `t3.medium` (2 vCPU, 4 GB) in `ap-south-1`, 20 GB EBS root volume
- k3s single-node Kubernetes
- Helm charts: `kube-prometheus-stack` (Alertmanager disabled), `opencost`
- Persistent state lives on the EBS volume, so stopping the instance keeps everything;
  only the port-forwards must be restarted and the public IP re-read.

## Mapping to objectives

- O2 (this semester): Online Boutique -> Prometheus -> OpenCost -> Grafana.
- O3: Python analytics layer reads OpenCost/Prometheus history to flag anomalies and forecast.
- O4: Recommendation engine compares allocation (requests) with usage to propose right-sizing,
  idle-resource clean-up and commitments.
- O5: Fault injection and independent validation against a sandbox environment.
