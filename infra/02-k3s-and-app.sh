#!/usr/bin/env bash
# Run ON the EC2 instance (ssh -i capstone-key.pem ubuntu@<IP>).
# Installs k3s and deploys the Online Boutique sample workload.
set -euo pipefail

curl -sfL https://get.k3s.io | sh -

mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown "$(id -u):$(id -g)" ~/.kube/config
grep -q KUBECONFIG ~/.bashrc || echo 'export KUBECONFIG=~/.kube/config' >> ~/.bashrc
export KUBECONFIG=~/.kube/config

kubectl get nodes

sudo apt update && sudo apt install -y git
git clone https://github.com/GoogleCloudPlatform/microservices-demo.git
kubectl apply -f microservices-demo/release/kubernetes-manifests.yaml

echo "Wait until all pods are 1/1 Running:  kubectl get pods"
