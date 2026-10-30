#!/usr/bin/env bash
set -euo pipefail

# Deploy all stacks in order (Network -> Security -> Storage -> Compute)
# Region is fixed to us-east-1. Adjust if you need another region but templates have AZ defaults for us-east-1.
# Usage:
#   NAME_TAG=grupo-01 KEY_NAME=my-key DB_PASSWORD=MyPass EXISTING_INSTANCE_PROFILE_NAME=LabInstanceProfile ./scripts/deploy-all-stacks.sh

NAME_TAG=${NAME_TAG:-grupo-01}
REGION=us-east-1
KEY_NAME=${KEY_NAME:-}
DB_PASSWORD=${DB_PASSWORD:-}
EXISTING_INSTANCE_PROFILE_NAME=${EXISTING_INSTANCE_PROFILE_NAME:-}

if [ -z "$KEY_NAME" ]; then
  echo "ERROR: KEY_NAME must be set (EC2 keypair for compute stack)."
  exit 1
fi

if [ -z "$DB_PASSWORD" ]; then
  echo "ERROR: DB_PASSWORD must be set (RDS master password)."
  exit 1
fi

echo "Deploying Network stack..."
aws cloudformation deploy --template-file 1-NETWORK-STACK.yml --stack-name ${NAME_TAG}-network --region $REGION --parameter-overrides NameTag=${NAME_TAG}

echo "Deploying Security stack..."
aws cloudformation deploy --template-file 2-SECURITY-STACK.yml --stack-name ${NAME_TAG}-security --region $REGION --parameter-overrides NameTag=${NAME_TAG}

echo "Deploying Storage stack..."
aws cloudformation deploy --template-file 4-STORAGE-STACK.yml --stack-name ${NAME_TAG}-storage --region $REGION --capabilities CAPABILITY_IAM --parameter-overrides NameTag=${NAME_TAG}

echo "Deploying Compute stack (this will force instances to pull images)..."
DEPLOY_TOKEN=$(date +%s)
ARGS=(--template-file 3-COMPUTE-STACK.yml --stack-name ${NAME_TAG}-compute --region $REGION --capabilities CAPABILITY_IAM --parameter-overrides)
ARGS+=(NameTag=${NAME_TAG} KeyName="$KEY_NAME" DBPassword="$DB_PASSWORD" DBAllocatedStorage="20" DeployToken="$DEPLOY_TOKEN")
if [ -n "$EXISTING_INSTANCE_PROFILE_NAME" ]; then
  ARGS+=(ExistingIamInstanceProfileName="$EXISTING_INSTANCE_PROFILE_NAME")
fi
aws cloudformation deploy "${ARGS[@]}"

echo "All stacks deployed. Outputs may take a few minutes to become available."
