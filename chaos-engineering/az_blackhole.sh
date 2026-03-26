#!/bin/bash
# 💥 Chaos Engineering: Simulated AZ Blackhole Attack
# This script simulates a complete network partition of us-east-1a
# by modifying Network ACLs to drop all inbound/outbound traffic.

VPC_ID="vpc-0123456abcdef"
TARGET_AZ="us-east-1a"

echo "⚠️  WARNING: Initiating Chaos Engineering Experiment in 3 seconds..."
echo "Target: Blackhole all traffic in $TARGET_AZ"
sleep 3

# Fetch the Subnet ID for the target AZ
SUBNET_ID=$(aws ec2 describe-subnets --filters "Name=vpc-id,Values=$VPC_ID" "Name=availability-zone,Values=$TARGET_AZ" --query "Subnets[0].SubnetId" --output text)

echo "💥 Found Subnet: $SUBNET_ID. Creating Deny-All Network ACL..."
# Create a Deny-All NACL
NACL_ID=$(aws ec2 create-network-acl --vpc-id $VPC_ID --query "NetworkAcl.NetworkAclId" --output text)

aws ec2 create-network-acl-entry --network-acl-id $NACL_ID --ingress --rule-number 100 --protocol -1 --port-range From=-1,To=-1 --cidr-block 0.0.0.0/0 --rule-action deny
aws ec2 create-network-acl-entry --network-acl-id $NACL_ID --egress --rule-number 100 --protocol -1 --port-range From=-1,To=-1 --cidr-block 0.0.0.0/0 --rule-action deny

echo "🔒 Replacing Subnet Association to drop traffic..."
ASSOC_ID=$(aws ec2 describe-network-acls --filters "Name=association.subnet-id,Values=$SUBNET_ID" --query "NetworkAcls[0].Associations[0].NetworkAclAssociationId" --output text)

aws ec2 replace-network-acl-association --association-id $ASSOC_ID --network-acl-id $NACL_ID

echo "☠️  AZ $TARGET_AZ is now completely isolated. Observability alerts should fire immediately."
