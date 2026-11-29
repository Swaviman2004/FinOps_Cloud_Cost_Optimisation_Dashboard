#!/usr/bin/env bash
# Run ON the EC2 instance (frontend port-forward on :8080 must be active).
# Self-terminating burst: 5000 requests, 50 concurrent. Traffic stays on localhost,
# so it adds no AWS data-transfer cost. Watch the Grafana panels for the spike.
set -euo pipefail
sudo apt install -y apache2-utils
ab -n 5000 -c 50 http://localhost:8080/
