#!/usr/bin/env bash
# Run from your laptop (needs AWS CLI configured with a non-root IAM user).
# Creates the key pair, security group and EC2 instance for the cluster.
set -euo pipefail

REGION="ap-south-1"
KEY_NAME="capstone-key"
SG_NAME="capstone-sg"
INSTANCE_TYPE="t3.medium"          # t3.small ran out of memory with the full monitoring stack
ALLOWED_CIDR="${ALLOWED_CIDR:-0.0.0.0/0}"   # tighten to "<your-ip>/32" where possible

aws configure set region "$REGION"
aws sts get-caller-identity          # should show user/capstone-dev, NOT :root

# 1. SSH key pair (private key is saved locally and must never be committed)
aws ec2 create-key-pair --key-name "$KEY_NAME" \
  --query 'KeyMaterial' --output text > "$KEY_NAME.pem"
chmod 400 "$KEY_NAME.pem"

# 2. Security group + ingress rules
SG_ID=$(aws ec2 create-security-group --group-name "$SG_NAME" \
  --description "Security group for FinOps capstone project" \
  --query 'GroupId' --output text)

# 22=SSH, 6443=K8s API, 8080=Online Boutique, 9090=OpenCost UI, 3000=Grafana, 9091=Prometheus UI
for PORT in 22 6443 8080 9090 3000 9091; do
  aws ec2 authorize-security-group-ingress --group-id "$SG_ID" \
    --protocol tcp --port "$PORT" --cidr "$ALLOWED_CIDR"
done

# 3. Latest Ubuntu 22.04 AMI in the region
AMI_ID=$(aws ec2 describe-images --owners 099720109477 \
  --filters "Name=name,Values=ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*" \
  --query 'sort_by(Images, &CreationDate)[-1].ImageId' --output text)

# 4. Launch the instance (20 GB root volume)
INSTANCE_ID=$(aws ec2 run-instances \
  --image-id "$AMI_ID" --instance-type "$INSTANCE_TYPE" \
  --key-name "$KEY_NAME" --security-group-ids "$SG_ID" \
  --block-device-mappings '[{"DeviceName":"/dev/sda1","Ebs":{"VolumeSize":20}}]' \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=capstone-finops}]' \
  --query 'Instances[0].InstanceId' --output text)

echo "Instance ID: $INSTANCE_ID   (save this - used by 06-daily-start-stop.sh)"
aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"
aws ec2 describe-instances --instance-ids "$INSTANCE_ID" \
  --query 'Reservations[0].Instances[0].PublicIpAddress' --output text
