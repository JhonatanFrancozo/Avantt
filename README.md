# Avantt

Implantação da infraestrutura
-----------------------------
Este repositório contém 4 templates CloudFormation: Network, Security, Storage e Compute. Para implantá-los na ordem correta e com valores padrão sensatos, use o script helper:

  NAME_TAG=avantt KEY_NAME=<sua-keypair> DB_PASSWORD=<senha-rds> [EXISTING_INSTANCE_PROFILE_NAME=<nome-do-instance-profile>] ./scripts/deploy-all-stacks.sh

Observações:
- Os scripts definem a região como `us-east-1` (os templates usam AZs padrão dessa região). Se precisar de outra região, ajuste os templates e parâmetros de AZ manualmente.
- Se você já possui um Instance Profile para o seu LabRole, passe o nome em `EXISTING_INSTANCE_PROFILE_NAME` para que o stack compute reutilize esse profile. Caso contrário, o template criará um EC2 role/profile automático.
- Em contas que não permitem `iam:CreateRole`, informe também `EXISTING_RDS_EXPORT_LAMBDA_ROLE_ARN` com uma role existente que confie em `lambda.amazonaws.com` e permita ler o segredo do RDS e gravar no prefixo `exports/` do bucket Bronze. No console, use o parâmetro `ExistingRdsExportLambdaRoleArn`.
- O deploy do compute define um `DeployToken` (timestamp) para forçar a atualização do LaunchTemplate/ASG — isso garante que novas instâncias façam `docker pull` das imagens.
- A exportação do RDS roda diariamente por padrão. A Lambda consulta a réplica MySQL na rede privada e grava CSVs de projetos/tarefas em `exports/` no bucket Bronze. O pipeline S3 continua por Silver e Gold.
- A Lambda exporta apenas IDs, nomes/status de projetos e tarefas, horas estimadas e prazo; não exporta usuários, e-mails, senhas ou tokens. O schema atual não tem apontamentos de horas trabalhadas, então a métrica Gold soma horas estimadas.
- Não há NAT Gateway. A rede usa um S3 Gateway Endpoint para o bucket Bronze e um endpoint privado do Secrets Manager para obter a senha do banco (o endpoint de interface do Secrets Manager tem custo por hora/AZ).
- Para acessar o RDS pelo CloudShell, atualize a stack Security e associe o output `CloudShellSecurityGroupId` ao ambiente CloudShell VPC na VPC `avantt`, usando uma subnet privada. Remova o SG do RDS da associação do CloudShell; a conexão ao banco usa a rota local da VPC e não requer acesso público, NAT ou Internet Gateway. O ambiente CloudShell é configurado separadamente no serviço CloudShell e não é criado por estes templates.
- O empacotamento da Lambda instala PyMySQL e Certifi durante o deploy; é necessário ter Python 3 e pip disponíveis junto ao AWS CLI.
- As imagens usadas nas instâncias (hard-coded) são:
  - `kevellyoliveira/avantt-front:latest`
  - `kevellyoliveira/avantt-backend:latest`
- Recomendo usar tags de versão (por exemplo `:v1.2.3`) em produção em vez de `:latest`. Posso alterar os templates para aceitar parâmetro de imagem/tag se preferir.
- Ao remover a infraestrutura, delete os stacks na ordem inversa (compute -> storage -> security -> network) e esvazie os buckets Bronze, Silver, Gold e de artefatos antes de deletar o storage stack. Em uma atualização de uma implantação antiga, esvazie também o bucket Source removido.

Exemplos de uso
- Deploy completo (recomendado):
  NAME_TAG=avantt KEY_NAME=minha-chave DB_PASSWORD=MinhaSenha EXISTING_INSTANCE_PROFILE_NAME=LabInstanceProfile ./scripts/deploy-all-stacks.sh

- Apenas o stack compute:
  NAME_TAG=avantt KEY_NAME=minha-chave DB_PASSWORD=MinhaSenha EXISTING_INSTANCE_PROFILE_NAME=LabInstanceProfile ./scripts/deploy-compute-stack.sh

O banco criado pelo stack usa o nome `sistema_gestao`, compatível com `db/avantt_BD_v4.sql`. Para alterar a frequência do export, passe `RdsExportScheduleExpression` ao stack Compute, por exemplo `rate(12 hours)`.
