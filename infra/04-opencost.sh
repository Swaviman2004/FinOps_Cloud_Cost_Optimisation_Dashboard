#!/usr/bin/env bash
# Run ON the EC2 instance. Installs OpenCost pointed at the existing Prometheus
# and registers a ServiceMonitor so Prometheus scrapes OpenCost's cost metrics.
set -euo pipefail
export KUBECONFIG=~/.kube/config

helm repo add opencost https://opencost.github.io/opencost-helm-chart
helm repo update

# The chart's default Prometheus address does not exist in our cluster, so we
# disable the internal setup and point at kube-prometheus-stack's service instead.
helm install opencost opencost/opencost \
  --namespace opencost --create-namespace \
  --set opencost.exporter.defaultClusterId=capstone-cluster \
  --set opencost.prometheus.internal.enabled=false \
  --set opencost.prometheus.external.enabled=true \
  --set opencost.prometheus.external.url=http://monitoring-kube-prometheus-prometheus.monitoring.svc.cluster.local:9090

kubectl apply -f "$(dirname "$0")/../k8s/servicemonitor-opencost.yaml"
kubectl get pods -n opencost
