# Avantt

Implantação da infraestrutura
-----------------------------
Este repositório contém 4 templates CloudFormation: Network, Security, Storage e Compute. Para implantá-los na ordem correta e com valores padrão sensatos, use o script helper:

  NAME_TAG=grupo-01 KEY_NAME=<sua-keypair> DB_PASSWORD=<senha-rds> [EXISTING_INSTANCE_PROFILE_NAME=<nome-do-instance-profile>] ./scripts/deploy-all-stacks.sh

Observações:
- Os scripts definem a região como `us-east-1` (os templates usam AZs padrão dessa região). Se precisar de outra região, ajuste os templates e parâmetros de AZ manualmente.
- Se você já possui um Instance Profile para o seu LabRole, passe o nome em `EXISTING_INSTANCE_PROFILE_NAME` para que o stack compute reutilize esse profile. Caso contrário, o template criará um EC2 role/profile automático.
- O deploy do compute define um `DeployToken` (timestamp) para forçar a atualização do LaunchTemplate/ASG — isso garante que novas instâncias façam `docker pull` das imagens.
- As imagens usadas nas instâncias (hard-coded) são:
  - `kevellyoliveira/avantt-front:latest`
  - `kevellyoliveira/avantt-backend:latest`
- Recomendo usar tags de versão (por exemplo `:v1.2.3`) em produção em vez de `:latest`. Posso alterar os templates para aceitar parâmetro de imagem/tag se preferir.
- Ao remover a infraestrutura, delete os stacks na ordem inversa (compute -> storage -> security -> network) e esvazie os buckets S3 antes de deletar o storage stack.

Exemplos de uso
- Deploy completo (recomendado):
  NAME_TAG=grupo-01 KEY_NAME=minha-chave DB_PASSWORD=MinhaSenha EXISTING_INSTANCE_PROFILE_NAME=LabInstanceProfile ./scripts/deploy-all-stacks.sh

- Apenas o stack compute:
  NAME_TAG=grupo-01 KEY_NAME=minha-chave DB_PASSWORD=MinhaSenha EXISTING_INSTANCE_PROFILE_NAME=LabInstanceProfile ./scripts/deploy-compute-stack.sh

Se quiser, eu também posso:
1. Alterar os templates para usar tags de imagem parametrizadas em vez de `:latest`.
2. Gerar instruções passo-a-passo (em PT-BR) para criar o database e o usuário `avantt` no console do RDS.
