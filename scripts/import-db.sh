#!/usr/bin/env bash
set -euo pipefail

# Import script for MySQL RDS
# Usage (examples):
#  DB_HOST=your-rds-endpoint.amazonaws.com DB_USER=admin DB_PASSWORD=secret bash scripts/import-db.sh
#  DB_HOST=your-rds-endpoint.amazonaws.com bash scripts/import-db.sh   # will prompt for user/password
# The SQL file defaults to db/avantt_BD_v4.sql but can be overridden with SQL_FILE env var.

SQL_FILE=${SQL_FILE:-db/avantt_BD_v4.sql}
DB_HOST=${DB_HOST:-}
DB_PORT=${DB_PORT:-3306}
# Default credentials (per request)
# WARNING: storing credentials in repository is insecure. These defaults were requested explicitly.
DB_USER=${DB_USER:-avantt}
DB_PASSWORD=${DB_PASSWORD:-avantt}
# Optional: target DB name (when importing into an existing DB)
DB_NAME=${DB_NAME:-}
# If set to 1/true, the script will skip the CREATE DATABASE / USE statements inside the SQL
# and import only the objects into the DB specified by DB_NAME. Use this when you don't have
# privileges to create a database on the RDS instance.
SKIP_DB_CREATE=${SKIP_DB_CREATE:-0}

usage() {
  cat <<EOF
Usage: DB_HOST=... [DB_PORT=...] [DB_USER=...] [DB_PASSWORD=...] bash $0

This script imports the SQL file into a MySQL-compatible RDS instance using the local mysql client.

Environment variables:
  DB_HOST       RDS endpoint (required)
  DB_PORT       RDS port (default: 3306)
  DB_USER       DB user (optional; if not set you'll be prompted)
  DB_PASSWORD   DB password (optional; if not set you'll be prompted)
  SQL_FILE      Path to SQL file (default: db/avantt_BD_v4.sql)
  DB_NAME       Optional target database name (when importing into an existing DB)
  SKIP_DB_CREATE If set to 1 or true, the script will strip CREATE DATABASE / USE statements
                from the SQL and import into DB_NAME (required when skipping DB creation).

Examples:
  DB_HOST=mydb.xxxx.us-east-1.rds.amazonaws.com DB_USER=admin DB_PASSWORD=secret bash $0
  DB_HOST=mydb.xxxx.us-east-1.rds.amazonaws.com bash $0

If you don't have the mysql client installed you can use the Docker approach described in db/README_IMPORT.md
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

if [ -z "$DB_HOST" ]; then
  echo "ERROR: DB_HOST is required. See usage below."
  usage
  exit 1
fi

if [ ! -f "$SQL_FILE" ]; then
  echo "ERROR: SQL file not found: $SQL_FILE"
  exit 1
fi

if ! command -v mysql >/dev/null 2>&1; then
  echo "mysql client not found on PATH."
  echo "Either install the mysql client (e.g. 'sudo apt install mysql-client' or 'brew install mysql-client')"
  echo "or use the Docker fallback from db/README_IMPORT.md"
  exit 1
fi

if [ -z "$DB_USER" ]; then
  # Prompt for user if not set
  read -r -p "DB user (leave blank for current user): " DB_USER
fi

if [ -z "$DB_PASSWORD" ]; then
  # Prompt for password (hidden)
  echo -n "DB password (leave blank to be prompted by mysql or if no password): "
  read -rs DB_PASSWORD
  echo
fi

echo "Importing $SQL_FILE -> $DB_HOST:$DB_PORT (user: ${DB_USER:-<empty>})"

# Build mysql command base
MYSQL_CMD=(mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER")
if [ -n "$DB_PASSWORD" ]; then
  MYSQL_CMD+=("-p$DB_PASSWORD")
fi

# If the user explicitly requested skipping DB creation, require DB_NAME
if [ "$SKIP_DB_CREATE" = "1" ] || [ "$SKIP_DB_CREATE" = "true" ] || [ "$SKIP_DB_CREATE" = "TRUE" ]; then
  if [ -z "$DB_NAME" ]; then
    echo "ERROR: DB_NAME is required when SKIP_DB_CREATE is set."
    exit 1
  fi
  MYSQL_CMD+=("-D" "$DB_NAME")

  # Use awk to strip CREATE DATABASE ... ; block and any USE statements, then pipe into mysql
  awk '
    BEGIN{skip=0}
    /^CREATE[[:space:]]+DATABASE/ { skip=1; next }
    skip==1 { if(/;[[:space:]]*$/) { skip=0; next } else next }
    /^USE[[:space:]]+/ { next }
    { print }
  ' "$SQL_FILE" | "${MYSQL_CMD[@]}"

else
  # If DB_NAME provided, pass it as default DB (mysql -D db)
  if [ -n "$DB_NAME" ]; then
    MYSQL_CMD+=("-D" "$DB_NAME")
  fi

  # Execute normally
  # Note: using arrays to avoid word-splitting issues
  "${MYSQL_CMD[@]}" < "$SQL_FILE"
fi

echo "Import completed."
