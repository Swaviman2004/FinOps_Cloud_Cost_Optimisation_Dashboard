# Grafana dashboard: "FinOps Cost Overview"

Data source: the Prometheus instance deployed by `kube-prometheus-stack`.
OpenCost metrics reach Prometheus through `k8s/servicemonitor-opencost.yaml`.

| Panel | Type | Query | Unit |
|---|---|---|---|
| Cost by namespace | Bar chart | `sum by (exported_namespace) (container_cpu_allocation) / scalar(sum(container_cpu_allocation)) * scalar(sum(node_total_hourly_cost))` | USD per hour |
| Total cluster cost rate | Time series | `sum(node_total_hourly_cost)` | USD per hour |
| CPU allocation vs usage | Time series | A: `sum(container_cpu_allocation)`<br>B: `sum(rate(container_cpu_usage_seconds_total[5m]))` | cores |

The gap between the two lines in the third panel is the over-provisioning that CP2's
right-sizing recommendations target.

## Export the dashboard JSON into this folder

In Grafana: open the dashboard -> **Export** -> **Export as JSON** -> save as
`dashboards/finops-cost-overview.json`, then commit it. Re-importing that file recreates the
dashboard.
