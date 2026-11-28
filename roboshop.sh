#!/bin/bash

AMI_ID="ami-07300d93018670078"  # Replace with a valid AMI ID for your region
INSTANCE_TYPE="t3.micro"
KEY_NAME="key"
SECURITY_GROUP_ID="sg-0930da00e930b7b0c"

for NAME in "${INSTANCES[@]}"; 
do
    echo "Launching EC2 instance..."

    # Launch instance and capture the Instance ID
    INSTANCE_ID=$(aws ec2 run-instances \
    --image-id "$AMI_ID" \
    --count 1 \
    --instance-type "$INSTANCE_TYPE" \
    --key-name "$KEY_NAME" \
    --security-group-ids "$SECURITY_GROUP_ID" \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]" \
    --query 'Instances[0].InstanceId' \
    --output text)

  echo "Created $NAME with ID: $INSTANCE_ID"
done