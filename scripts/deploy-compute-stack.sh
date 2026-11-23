#!/usr/bin/env bash
set -euo pipefail

# Deploy do stack de compute (CloudFormation) e força um rolling update para que as instâncias
# realizem o pull das imagens mais recentes.
# O script define DeployToken com o timestamp atual para forçar alteração no LaunchTemplate;
# a UpdatePolicy (AutoScalingRollingUpdate) do ASG realizará a substituição gradual das instâncias
# e as novas instâncias executarão o user-data que faz o docker pull.
#
# Uso:
#   KEY_NAME=minha-chave DB_PASSWORD=MinhaSenha REGION=us-east-1 ./scripts/deploy-compute-stack.sh
#
# Variáveis de ambiente (podem ser setadas alternativamente no script):
#   STACK_NAME (padrão: avantt-compute)
#   NAME_TAG (padrão: avantt)
#   REGION (padrão: us-east-1)
#   KEY_NAME (obrigatório)
#   DB_PASSWORD (obrigatório)
#   DB_ALLOCATED_STORAGE (opcional)
#   EXISTING_INSTANCE_PROFILE_NAME (opcional: nome do Instance Profile a reutilizar)
#   EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN (opcional: ARN da role existente da Lambda de exportação)

STACK_NAME=${STACK_NAME:-avantt-compute}
NAME_TAG=${NAME_TAG:-avantt}
REGION=${REGION:-us-east-1}
KEY_NAME=${KEY_NAME:-}
DB_PASSWORD=${DB_PASSWORD:-}
DB_ALLOCATED_STORAGE=${DB_ALLOCATED_STORAGE:-20}
EXISTING_INSTANCE_PROFILE_NAME=${EXISTING_INSTANCE_PROFILE_NAME:-}
EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN=${EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN:-}

if [ -z "$KEY_NAME" ]; then
  echo "ERRO: KEY_NAME deve ser informado. Exemplo: KEY_NAME=minha-chave $0"
  exit 1
fi

if [ -z "$DB_PASSWORD" ]; then
  echo "ERRO: DB_PASSWORD deve ser informado. Exemplo: DB_PASSWORD=MinhaSenha $0"
  exit 1
fi

ARTIFACT_BUCKET=$(aws cloudformation describe-stacks \
  --stack-name "${NAME_TAG}-storage" \
  --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='LambdaArtifactBucketName'].OutputValue | [0]" \
  --output text)
if [ -z "$ARTIFACT_BUCKET" ] || [ "$ARTIFACT_BUCKET" = "None" ]; then
  echo "ERRO: implante o stack Storage antes do Compute para criar o bucket de artefatos."
  exit 1
fi

RDS_EXPORT_CODE_KEY=$(bash "$(dirname "$0")/package-rds-export.sh" "$ARTIFACT_BUCKET" "$REGION")

DEPLOY_TOKEN=$(date +%s)

echo "Iniciando deploy do stack CloudFormation '$STACK_NAME' na região $REGION (deploy token: $DEPLOY_TOKEN)"


# Monta argumentos do deploy e adiciona condicionalmente o parâmetro do instance profile existente
ARGS=(--template-file 3-COMPUTE-STACK.yml --stack-name "$STACK_NAME" --region "$REGION" --capabilities CAPABILITY_IAM --parameter-overrides)
ARGS+=(NameTag="$NAME_TAG" KeyName="$KEY_NAME" DBPassword="$DB_PASSWORD" DBAllocatedStorage="$DB_ALLOCATED_STORAGE" DeployToken="$DEPLOY_TOKEN" RdsExportCodeKey="$RDS_EXPORT_CODE_KEY")

if [ -n "$EXISTING_INSTANCE_PROFILE_NAME" ]; then
  ARGS+=(ExistingIamInstanceProfileName="$EXISTING_INSTANCE_PROFILE_NAME")
fi

if [ -n "$EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN" ]; then
  ARGS+=(ExistingRdsExportLambdaRoleArn="$EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN")
fi

aws cloudformation deploy "${ARGS[@]}"

echo "Deploy concluído. Se o stack atualizou o LaunchTemplate, o ASG fará um rolling update e novas instâncias irão realizar o pull das imagens." 
