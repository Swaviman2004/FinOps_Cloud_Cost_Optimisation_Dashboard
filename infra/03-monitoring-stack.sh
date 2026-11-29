#!/usr/bin/env bash
# Run ON the EC2 instance. Installs Helm + Prometheus, kube-state-metrics, Grafana.
set -euo pipefail
export KUBECONFIG=~/.kube/config

curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Alertmanager disabled: not needed for this project's scope (saves memory).
# Run as ONE command and wait for it to finish; Ctrl+C cancels the release.
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace \
  --set alertmanager.enabled=false \
  --timeout 10m

kubectl get pods -n monitoring
