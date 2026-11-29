# Requirements and status

## Functional

| ID | Requirement | Status |
|---|---|---|
| FR-1 | Ingest OpenCost/billing data and validate provenance, schema, units | Done - OpenCost data flows through Prometheus |
| FR-2 | Reproduce spend visualisation and trend analysis via a scripted reference path | Done - `infra/` scripts + 3 Grafana panels |
| FR-3 | Spend-anomaly detection and cost forecast as a separately testable subsystem | Planned (CP2, O3) |
| FR-4 | Right-sizing recommendations with defined contracts | Planned (CP2, O4) |
| FR-5 | Idle-resource detection | Planned (CP2, O4) |
| FR-6 | Commitment recommendations | Planned (CP2, O4) |
| FR-7 | Complete demonstrable dashboard (not an isolated component) | Partial - reference dashboard live, full system in CP2 |
| FR-8 | Detect billing-data complexity (NT-1), degrade safely, retain recovery evidence | Planned (CP2) |

## Non-functional

| ID | Requirement | Status |
|---|---|---|
| NFR-1 | Meet KPI targets under AC-1/AC-4 | Baseline being captured; formal measurement in CP2 |
| NFR-2 | Pass all mandatory negative tests | Planned (CP2) |
| NFR-3 | Define SLOs (availability, tail latency, recovery, integrity) | To be defined |
| NFR-4 | No silent state loss or duplicate work under retries/failures | Planned (CP2) |
| NFR-5 | Version control, automated tests, documented interfaces, clean-environment build | Done - this repository (`infra/`, `analytics/`, `docs/`) |
| NFR-6 | Logs, health indicators, operator guidance, verified recovery | Partial - health checks and start/stop runbook; recovery tests planned |

## Constraints

- Limited AWS credits, so the instance is stopped when idle.
- Local development machine (8 GB RAM) could not host the full stack (see defect log).
- Open-source tooling only (OpenCost, Prometheus, Grafana).
