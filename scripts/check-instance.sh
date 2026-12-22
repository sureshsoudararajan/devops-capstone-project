#!/bin/bash

set -e
export AWS_PAGER=""
cd ~/devops-capstone-project/terraform

INSTANCE_ID=$(terraform output -raw ec2_instance_id)

echo "Checking EC2 instance: $INSTANCE_ID"

aws ec2 describe-instances \
  --instance-ids "$INSTANCE_ID" \
  --query "Reservations[0].Instances[0].State.Name" \
  --output text