#!/usr/bin/env bash
# Run ON the EC2 instance after every (re)start - port-forwards do not persist.
# Runs each forward in the background; logs go to /tmp/pf-*.log
export KUBECONFIG=~/.kube/config

nohup kubectl port-forward --address 0.0.0.0 deployment/frontend 8080:8080 > /tmp/pf-frontend.log 2>&1 &
nohup kubectl port-forward --address 0.0.0.0 svc/opencost 9090:9090 -n opencost > /tmp/pf-opencost.log 2>&1 &
nohup kubectl port-forward --address 0.0.0.0 svc/monitoring-grafana 3000:80 -n monitoring > /tmp/pf-grafana.log 2>&1 &
nohup kubectl port-forward --address 0.0.0.0 svc/monitoring-kube-prometheus-prometheus 9091:9090 -n monitoring > /tmp/pf-prometheus.log 2>&1 &

echo "Online Boutique :8080 | OpenCost UI :9090 | Grafana :3000 | Prometheus :9091"
echo "Grafana admin password:"
kubectl get secret -n monitoring monitoring-grafana -o jsonpath="{.data.admin-password}" | base64 --decode; echo
