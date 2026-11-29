# Testing

## Strategy

| Level | What is tested | How | Status |
|---|---|---|---|
| Unit | Cost-analysis logic (`analytics/cost_analyzer.py`) | `pytest`, synthetic data | 8 / 8 passing |
| Configuration | Manifests and Helm values apply cleanly | `kubectl get pods -A`, Helm release status | Done |
| Integration | Prometheus scrapes OpenCost; Grafana queries Prometheus | Prometheus Targets page (`opencost` = UP), panels render data | Done |
| System / load | Dashboard reflects a traffic surge | `infra/07-load-test.sh` (5000 requests, 50 concurrent) | Done - spike visible in Grafana |
| Negative / fault injection | Safe degraded behaviour (NT-1..NT-5) | Kill pods, stop Prometheus, bad data | Planned (CP2) |

## Unit tests

`analytics/test_cost_analyzer.py` tests total cost, highest-cost namespace, sorted breakdown and
over-budget flagging, including empty-input edge cases.

The test data is **synthetic**: hand-written dictionaries shaped like OpenCost's
`/allocation/compute` response, with expected values calculated by hand (for example
1.50 + 0.30 + 0.05 = 1.85). This isolates the logic from the live cluster so results are
deterministic. The live fetch path (`fetch_namespace_costs`) is exercised separately against a
running OpenCost instance.

```bash
cd analytics && pytest -v        # 8 passed
```

## Defect log (found and fixed during the build)

| # | Symptom | Root cause | Fix |
|---|---|---|---|
| 1 | Pods crash-looping locally (exit 137, probe timeouts) | 8 GB machine starved by app + monitoring stack | Moved to AWS EC2 |
| 2 | `t3.small`: API server TLS handshake timeout, 74 Mi free, load avg 8.66 | Memory exhaustion under full stack | Moved to `t3.medium` |
| 3 | OpenCost CrashLoopBackOff | Default Prometheus URL did not exist in the cluster | Set external Prometheus URL |
| 4 | Helm: "Only use one of the prometheus setups" | Internal and external Prometheus both enabled | Disabled the internal option |
| 5 | Grafana 404 adding OpenCost as a data source | Port 9003 is a scrape endpoint, not a query API | Scrape via ServiceMonitor; query through Prometheus |
| 6 | OpenCost target missing in Prometheus | ServiceMonitor used port name `opencost`; Service port is named `http` | Corrected the port name |
| 7 | "Cost" panel showed bytes | Panel queried memory allocation, not cost | Replaced with allocation-share x hourly cost, USD unit |
| 8 | Helm release cancelled | Ctrl+C sent while install was still running | Run install as a single command and wait |
| 9 | Non-free-tier instance launch refused | Account on the AWS Free Plan | Upgraded the account plan |
| 10 | Root access keys in use | Keys created on the root account | Created a dedicated IAM user, removed root keys |

## Known reconciliation note

OpenCost's home page shows an **accumulated** cost over its window, while the Grafana panel
`sum(node_total_hourly_cost)` shows an **instantaneous $/hour rate**. They agree once the rate is
multiplied by elapsed hours; the panel is labelled as a rate.

## Planned negative tests (CP2)

NT-1 billing-data complexity, NT-2 attribution accuracy, NT-3 unsafe recommendation,
NT-4 saturation / tail latency, NT-5 insufficient telemetry. Examples: delete the OpenCost pod
and confirm Prometheus reports the target DOWN rather than serving stale data; scale a service to
zero and confirm its cost drops; stop Prometheus and confirm Grafana shows "No data".
