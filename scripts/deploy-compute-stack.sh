#!/usr/bin/env bash
set -euo pipefail

# Deploy the compute CloudFormation stack and force a rolling update so instances pull the latest images.
# This script sets DeployToken to current timestamp to trigger LaunchTemplate change and the ASG
# UpdatePolicy (AutoScalingRollingUpdate) will perform a rolling replacement so new instances pull images.
#
# Usage:
#   KEY_NAME=my-key DB_PASSWORD=SuperSecret REGION=us-east-1 ./scripts/deploy-compute-stack.sh
#
# Environment variables (alternatively set in the script):
#   STACK_NAME (default: avantt-compute)
#   REGION (default: us-east-1)
#   KEY_NAME (required)
#   DB_PASSWORD (required)
#   DB_ALLOCATED_STORAGE (optional override)

STACK_NAME=${STACK_NAME:-avantt-compute}
NAME_TAG=${NAME_TAG:-grupo-01}
REGION=${REGION:-us-east-1}
KEY_NAME=${KEY_NAME:-}
DB_PASSWORD=${DB_PASSWORD:-}
DB_ALLOCATED_STORAGE=${DB_ALLOCATED_STORAGE:-20}
EXISTING_INSTANCE_PROFILE_NAME=${EXISTING_INSTANCE_PROFILE_NAME:-}

if [ -z "$KEY_NAME" ]; then
  echo "ERROR: KEY_NAME must be set. Example: KEY_NAME=my-key $0"
  exit 1
fi

if [ -z "$DB_PASSWORD" ]; then
  echo "ERROR: DB_PASSWORD must be set. Example: DB_PASSWORD=MyPass123 $0"
  exit 1
fi

DEPLOY_TOKEN=$(date +%s)

echo "Deploying CloudFormation stack $STACK_NAME to region $REGION (deploy token: $DEPLOY_TOKEN)"


# Build deploy args so we can conditionally add the existing instance profile parameter
ARGS=(--template-file 3-COMPUTE-STACK.yml --stack-name "$STACK_NAME" --region "$REGION" --capabilities CAPABILITY_IAM --parameter-overrides)
ARGS+=(NameTag="$NAME_TAG" KeyName="$KEY_NAME" DBPassword="$DB_PASSWORD" DBAllocatedStorage="$DB_ALLOCATED_STORAGE" DeployToken="$DEPLOY_TOKEN")

if [ -n "$EXISTING_INSTANCE_PROFILE_NAME" ]; then
  ARGS+=(ExistingIamInstanceProfileName="$EXISTING_INSTANCE_PROFILE_NAME")
fi

aws cloudformation deploy "${ARGS[@]}"

echo "Deploy finished. If the stack updated the LaunchTemplate, ASG will perform a rolling update and new instances will pull image(s)."
