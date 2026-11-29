#!/usr/bin/env bash
# Run from your laptop. Stopping the instance when idle is the main cost control.
# Usage: INSTANCE_ID=i-xxxxxxxx ./06-daily-start-stop.sh start|stop|status
set -euo pipefail
: "${INSTANCE_ID:?Set INSTANCE_ID first}"

case "${1:-status}" in
  start)
    aws ec2 start-instances --instance-ids "$INSTANCE_ID" >/dev/null
    aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"
    echo "Started. NOTE: the public IP changes on every start:" ;;
  stop)
    aws ec2 stop-instances --instance-ids "$INSTANCE_ID" >/dev/null
    echo "Stopping (compute billing ends; EBS storage persists)." ;;
esac

aws ec2 describe-instances --instance-ids "$INSTANCE_ID" \
  --query 'Reservations[0].Instances[0].[State.Name,PublicIpAddress]' --output text
