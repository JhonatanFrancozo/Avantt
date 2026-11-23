#!/usr/bin/env bash
set -euo pipefail

# Implanta todos os stacks na ordem (Network -> Security -> Storage -> Compute)
# A região está fixa para us-east-1. Ajuste se precisar de outra região (os templates usam AZs padrão para us-east-1).
# Uso:
#   NAME_TAG=avantt KEY_NAME=minha-chave DB_PASSWORD=MinhaSenha EXISTING_INSTANCE_PROFILE_NAME=LabInstanceProfile ./scripts/deploy-all-stacks.sh

NAME_TAG=${NAME_TAG:-avantt}
REGION=us-east-1
BUCKET_PREFIX=${BUCKET_PREFIX:-$NAME_TAG}
KEY_NAME=${KEY_NAME:-}
DB_PASSWORD=${DB_PASSWORD:-}
EXISTING_INSTANCE_PROFILE_NAME=${EXISTING_INSTANCE_PROFILE_NAME:-}
EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN=${EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN:-}

if [ -z "$KEY_NAME" ]; then
  echo "ERRO: KEY_NAME deve ser informado (par chave EC2 para o stack compute)."
  exit 1
fi

if [ -z "$DB_PASSWORD" ]; then
  echo "ERRO: DB_PASSWORD deve ser informado (senha master do RDS)."
  exit 1
fi

echo "Implantando stack de Network..."
aws cloudformation deploy --template-file 1-NETWORK-STACK.yml --stack-name ${NAME_TAG}-network --region $REGION --parameter-overrides NameTag=${NAME_TAG}

echo "Implantando stack de Security..."
aws cloudformation deploy --template-file 2-SECURITY-STACK.yml --stack-name ${NAME_TAG}-security --region $REGION --parameter-overrides NameTag=${NAME_TAG}

echo "Implantando stack de Storage..."
aws cloudformation deploy --template-file 4-STORAGE-STACK.yml --stack-name ${NAME_TAG}-storage --region $REGION --capabilities CAPABILITY_IAM --parameter-overrides NameTag=${NAME_TAG} BucketPrefix=${BUCKET_PREFIX}

ARTIFACT_BUCKET=$(aws cloudformation describe-stacks \
  --stack-name ${NAME_TAG}-storage \
  --region $REGION \
  --query "Stacks[0].Outputs[?OutputKey=='LambdaArtifactBucketName'].OutputValue | [0]" \
  --output text)
if [ -z "$ARTIFACT_BUCKET" ] || [ "$ARTIFACT_BUCKET" = "None" ]; then
  echo "ERRO: não foi possível obter o bucket de artefatos do stack Storage."
  exit 1
fi

echo "Empacotando a Lambda de exportação do RDS..."
RDS_EXPORT_CODE_KEY=$(bash ./scripts/package-rds-export.sh "$ARTIFACT_BUCKET" "$REGION")

echo "Implantando stack de Compute (isso forçará as instâncias a puxarem as imagens)..."
DEPLOY_TOKEN=$(date +%s)
ARGS=(--template-file 3-COMPUTE-STACK.yml --stack-name ${NAME_TAG}-compute --region $REGION --capabilities CAPABILITY_IAM --parameter-overrides)
ARGS+=(NameTag=${NAME_TAG} KeyName="$KEY_NAME" DBPassword="$DB_PASSWORD" DBAllocatedStorage="20" DeployToken="$DEPLOY_TOKEN" RdsExportCodeKey="$RDS_EXPORT_CODE_KEY")
if [ -n "$EXISTING_INSTANCE_PROFILE_NAME" ]; then
  ARGS+=(ExistingIamInstanceProfileName="$EXISTING_INSTANCE_PROFILE_NAME")
fi
if [ -n "$EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN" ]; then
  ARGS+=(ExistingRdsExportLambdaRoleArn="$EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN")
fi
aws cloudformation deploy "${ARGS[@]}"

echo "All stacks deployed. Outputs may take a few minutes to become available."
