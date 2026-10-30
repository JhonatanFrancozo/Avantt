Importando db/avantt_BD_v4.sql para RDS (MySQL/MariaDB)
===============================================

Resumo
------
O arquivo db/avantt_BD_v4.sql foi adicionado ao repositório. Ele contém a definição do schema
e inserts iniciais. O script scripts/import-db.sh facilita a importação em uma instância RDS
(MySQL / MariaDB).

Observação importante
---------------------
- O SQL foi escrito para MySQL/MariaDB (usa AUTO_INCREMENT, ENUM, CREATE DATABASE, CURDATE(), DATEDIFF, etc.).
- Se sua RDS for PostgreSQL, o arquivo não é compatível e será necessário adaptar o schema.
- Se sua RDS for Aurora Serverless (Data API), o processo de import é diferente — me avise e eu preparo um fluxo com aws-cli/SDK.

Pré-requisitos
--------------
- Acesso de rede (seu IP ou instancia de CI deve estar liberado no security group da RDS).
- Usuário com permissões para criar schema/tabelas (ou pelo menos permissões necessárias para executar o script).
- Cliente mysql instalado localmente (ou Docker disponível).

Usando o script (recomendado)
-----------------------------
1. Torne o script executável (opcional):

   chmod +x scripts/import-db.sh

2. Execute definindo as variáveis necessárias:

   DB_HOST=<RDS_ENDPOINT> bash scripts/import-db.sh

   Exemplos:
   DB_HOST=mydb.xxxx.us-east-1.rds.amazonaws.com bash scripts/import-db.sh
   DB_HOST=mydb.xxxx.us-east-1.rds.amazonaws.com DB_USER=admin DB_PASSWORD=secret bash scripts/import-db.sh

   Observação: por padrão (conforme solicitado), o script usa DB_USER=avantt e DB_PASSWORD=avantt se você
   não sobrescrever essas variáveis. Mudar esses valores via variáveis de ambiente ainda funciona.

Opção: importar dentro de um banco já existente
----------------------------------------------
Se você não tem permissão para criar databases na instância RDS (caso comum em ambientes restritos),
é possível importar apenas as tabelas/objetos dentro de um banco já existente. Para isso:

- Crie previamente um database (uma vez) usando um usuário com permissão (ou peça ao administrador).
- Execute o script passando DB_NAME e ativando SKIP_DB_CREATE:

  DB_HOST=<endpoint> DB_USER=<user> DB_PASSWORD=<pwd> DB_NAME=<existing_db> SKIP_DB_CREATE=1 bash scripts/import-db.sh

O script vai filtrar as instruções CREATE DATABASE / USE do arquivo SQL e importar somente as
criações de tabelas, índices, views e inserts para o database especificado em DB_NAME.

Observação: se você fornecer DB_NAME, mas NÃO setar SKIP_DB_CREATE, o script tentará executar o SQL
na ordem original (incluindo CREATE DATABASE). Se o usuário tiver permissão, a database será criada;
caso contrário o comando falhará.

Usando o cliente mysql diretamente
---------------------------------
Se preferir usar o cliente mysql direto:

  mysql -h <endpoint> -P 3306 -u <user> -p < db/avantt_BD_v4.sql

Será pedido a senha na execução (ou use -p<senha> para passar inline — cuidado com histórico/processos).

Usando Docker (quando não há cliente instalado)
-----------------------------------------------
Exemplo com imagem oficial (substitua variáveis):

  docker run --rm -i mysql:8.0 \
    sh -c 'exec mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASSWORD"' \
    < db/avantt_BD_v4.sql

No Windows/PowerShell a sintaxe é ligeiramente diferente — recomendo usar WSL ou Git Bash.

Possíveis problemas e soluções rápidas
-------------------------------------
- Erro de permissão para CREATE DATABASE: o usuário não tem permissão para criar databases. Execute apenas dentro de um DB existente ou conceda privilégios.
- Conexão recusada / timeout: verifique security group da RDS e se o endpoint/porta estão corretos.
- Charset/collation: o script define utf8mb4; se sua instância tiver configuração diferente, adapte conforme necessário.

Se quiser, eu também posso:
1. Ajustar o SQL para não criar o banco (apenas criar tabelas em um DB existente).
2. Gerar um script PowerShell específico para Windows.
3. Preparar um fluxo para Aurora Serverless usando AWS Data API.

Arquivo sem CREATE DATABASE/USE
--------------------------------
Um arquivo pronto para importação em um database já existente foi adicionado: `db/avantt_BD_v4.no_db.sql`.
Use esse arquivo quando quiser importar diretamente em um DB já criado (evita a necessidade de permissões
para CREATE DATABASE). Exemplo:

  DB_HOST=<endpoint> DB_USER=avantt DB_PASSWORD=avantt DB_NAME=<existing_db> SKIP_DB_CREATE=1 bash scripts/import-db.sh

Ou use o cliente mysql diretamente:

  mysql -h <endpoint> -P 3306 -u avantt -p <existing_db> < db/avantt_BD_v4.no_db.sql
