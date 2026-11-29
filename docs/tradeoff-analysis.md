# Trade-off analysis

| # | Decision | Chosen | Rejected | Why |
|---|---|---|---|---|
| 1 | Dev environment | AWS EC2 | Local Kind (8 GB Mac) | Real AWS pricing for OpenCost; local machine crash-looped pods under the monitoring stack |
| 2 | Kubernetes hosting | EC2 + k3s (dev), EKS for a short final demo | EKS full-time | EKS control plane bills ~$0.10/h even idle; k3s exposes the same Kubernetes API |
| 3 | Instance size | t3.medium | t3.small | t3.small measured at 74 Mi free RAM, load average 8.66 and API-server TLS timeouts once Prometheus was added |
| 4 | Cost stack | OpenCost + Prometheus + Grafana | Kubecost, CloudWatch / Cost Explorer | CloudWatch cannot see pods or namespaces; Kubecost is commercial; the open stack is fully customisable |
| 5 | Kubernetes distribution | k3s | kubeadm | Smaller control-plane footprint leaves more RAM for workloads |
| 6 | Credentials | Dedicated IAM user | Root access keys | Least privilege and revocable; root keys were created by mistake and replaced |
| 7 | Load testing | Apache Bench | k6 / Locust | Self-terminating one-line burst is enough to show a spike; k6/Locust kept for CP2 fault campaigns |

## Criteria used

Cost, resource footprint, fidelity to a real cloud-native deployment, customisability,
setup complexity, and security. Decisions 3 and 1 are backed by measured failures
(see `testing.md`), not assumptions.
