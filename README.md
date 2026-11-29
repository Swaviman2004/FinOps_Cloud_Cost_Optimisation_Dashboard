# FinOps Cloud-Cost Optimisation Dashboard

Capstone project (CP1 + CP2) · Cloud Native Software Engineering

A Kubernetes-native FinOps platform that attributes cloud spend to namespaces and workloads,
visualises cost trends, and (in CP2) detects spend anomalies, forecasts cost and recommends
quantified savings. Runs on AWS (EC2 + k3s) using OpenCost, Prometheus and Grafana.

> **Team:** _add names and roles here_

## Problem

Cloud bills stop at "EC2 instance". They do not show which Kubernetes namespace or workload is
responsible for the spend, so over-provisioned and idle workloads go unnoticed. This project
translates infrastructure-level billing into workload-level cost attribution and, later, actions.

## Architecture

```mermaid
flowchart TD
    subgraph AWS["AWS (ap-south-1) - EC2 t3.medium, k3s cluster"]
        APP["Online Boutique<br/>(10 microservices)"]
        KUBELET["Kubelet / cAdvisor<br/>usage metrics"]
        OC["OpenCost<br/>cost metrics :9003"]
        PROM["Prometheus<br/>scrapes every 30s"]
        GRAF["Grafana<br/>dashboards"]
        PY["Python analytics layer<br/>(CP2: anomaly + forecast)"]
    end
    APP --> KUBELET
    KUBELET -- scrape --> PROM
    OC -- scrape --> PROM
    PROM -- usage queries --> OC
    PROM -- PromQL --> GRAF
    PROM -- HTTP API --> PY
    GRAF --> USER["Browser"]
```

Every connection is a **pull**: Prometheus scrapes the exporters, and Grafana queries Prometheus
on dashboard load. Details in [`docs/architecture.md`](docs/architecture.md).

## Status

| Objective | Scope | Status |
|---|---|---|
| O1 | Problem, scope, requirements, architecture | Done (see `docs/`) |
| O2 | Reference: spend visualisation + trend analysis | **Done** - live on AWS, 3 Grafana panels |
| O3 | Spend-anomaly detection + cost forecast | Planned (CP2) |
| O4 | Savings recommendations (right-sizing, idle, commitments) | Planned (CP2) |
| O5 | Independent validation, negative tests, impact | Planned (CP2) |

## Repository layout

```
infra/        Scripts that rebuild the whole environment from scratch (01..07)
k8s/          Kubernetes manifests (ServiceMonitor wiring OpenCost into Prometheus)
analytics/    Python analytics module + unit tests (cost_analyzer.py)
dashboards/   Grafana panel queries (and exported dashboard JSON)
docs/         Requirements, architecture, trade-off analysis, testing
evidence/     Screenshots and logs referenced by the docs
```

## Reproduce the environment

Prerequisites: AWS CLI configured with a **non-root IAM user**, an AWS account with EC2 access.

```bash
# from your laptop
./infra/01-aws-setup.sh                 # key pair, security group, t3.medium instance

# on the instance (ssh -i capstone-key.pem ubuntu@<IP>)
./infra/02-k3s-and-app.sh               # k3s + Online Boutique
./infra/03-monitoring-stack.sh          # Helm + Prometheus + kube-state-metrics + Grafana
./infra/04-opencost.sh                  # OpenCost + ServiceMonitor
./infra/05-port-forwards.sh             # expose UIs (re-run after every restart)
```

Then open `http://<IP>:3000` (Grafana), `:9090` (OpenCost UI), `:8080` (Online Boutique).
Build the dashboard from [`dashboards/README.md`](dashboards/README.md).

Cost control: `INSTANCE_ID=<id> ./infra/06-daily-start-stop.sh stop` when idle (the public IP
changes on every start).

## Run the unit tests

No AWS or cluster needed - the tests use synthetic data shaped like OpenCost's API response.

```bash
cd analytics
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
pytest -v
pytest --cov=cost_analyzer      # optional coverage report
```

## Security notes

- Credentials and keys are git-ignored (`*.pem`, `.env`). Never commit them.
- A dedicated IAM user is used instead of root credentials.
- The scripts open ports to `0.0.0.0/0` by default for a short-lived learning environment;
  set `ALLOWED_CIDR=<your-ip>/32` to restrict access.

## Documentation

- [Requirements (FR / NFR) and status](docs/requirements.md)
- [Architecture and data flow](docs/architecture.md)
- [Trade-off analysis](docs/tradeoff-analysis.md)
- [Testing strategy, results and defect log](docs/testing.md)
