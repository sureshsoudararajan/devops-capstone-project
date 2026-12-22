#!/bin/bash

set -euo pipefail
export AWS_PAGER=""
cd "$(dirname "$0")/../terraform"

echo "================================="
echo "DevOps Capstone Infrastructure"
echo "================================="

echo ""
echo "Checking Terraform configuration..."

terraform validate

echo ""
echo "Checking EC2 instance..."

INSTANCE_ID=$(terraform output -raw ec2_instance_id)

aws ec2 describe-instances \
  --instance-ids "$INSTANCE_ID" \
  --query "Reservations[0].Instances[0].State.Name" \
  --output text

echo ""
echo "Checking VPC..."

VPC_ID=$(terraform output -raw vpc_id)

aws ec2 describe-vpcs \
  --vpc-ids "$VPC_ID" \
  --query "Vpcs[0].State" \
  --output text

echo ""
echo "Checking Security Group..."

SG_ID=$(terraform output -raw app_security_group_id)

aws ec2 describe-security-groups \
  --group-ids "$SG_ID" \
  --query "SecurityGroups[0].GroupName" \
  --output text

echo ""
echo "Infrastructure validation completed."