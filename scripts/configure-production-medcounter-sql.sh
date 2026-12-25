#!/usr/bin/env bash
# MedCounter production SQL: MedCounter DB + medcounter_app login; update medcounter .env.production
#
#   export PRODUCTION_DB_PASSWORD='your-strong-app-password'
#   bash /opt/apps/infrastructure/scripts/configure-production-medcounter-sql.sh
set -euo pipefail
# Interactive shells expand `!` inside double quotes; SA passwords often end with `!`.
set +H 2>/dev/null || true

SQLSERVER_CONTAINER="${SQLSERVER_CONTAINER:-erp-sqlserver}"
APPS_ROOT="${APPS_ROOT:-/opt/apps}"
INFRA_DIR="${INFRA_DIR:-$APPS_ROOT/infrastructure}"
MEDCOUNTER_DIR="${MEDCOUNTER_DIR:-$APPS_ROOT/medcounter}"
DB_NAME="${DB_NAME:-MedCounter}"
LOGIN="${LOGIN:-medcounter_app}"
ENV_FILE="${ENV_FILE:-$MEDCOUNTER_DIR/.env.production}"
UPDATE_ENV="${UPDATE_ENV:-true}"

: "${PRODUCTION_DB_PASSWORD:?Set PRODUCTION_DB_PASSWORD for medcounter_app}"

read_sa_password() {
  local sa_env="$INFRA_DIR/shared/.env" line val
  [[ -f "$sa_env" ]] || { echo "Missing $sa_env" >&2; return 1; }
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ "$line" != MSSQL_SA_PASSWORD=* ]] && continue
    val="${line#MSSQL_SA_PASSWORD=}"
    val="${val#"${val%%[![:space:]]*}"}"
    [[ "$val" =~ ^\"(.*)\"$ ]] && val="${BASH_REMATCH[1]}"
    [[ "$val" =~ ^\'(.*)\'$ ]] && val="${BASH_REMATCH[1]}"
    printf '%s' "$val"
    return 0
  done < "$sa_env"
  echo "MSSQL_SA_PASSWORD not in $sa_env" >&2
  return 1
}

sql_escape() {
  printf '%s' "$1" | sed "s/'/''/g"
}

sqlcmd_sa() {
  local sa_pw="$1"
  shift
  docker exec "$SQLSERVER_CONTAINER" /opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U sa -P "$sa_pw" -C -b "$@"
}

SA_PASSWORD="$(read_sa_password)"
APP_PW_SQL="$(sql_escape "$PRODUCTION_DB_PASSWORD")"

echo "Ensure database $DB_NAME exists..."
sqlcmd_sa "$SA_PASSWORD" -i /docker-entrypoint-initdb.d/04-medcounter-production-database.sql

sqlcmd_sa "$SA_PASSWORD" -Q "
SET NOCOUNT ON;
IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'${LOGIN}')
    ALTER LOGIN [${LOGIN}] WITH PASSWORD = N'${APP_PW_SQL}';
ELSE
    CREATE LOGIN [${LOGIN}] WITH PASSWORD = N'${APP_PW_SQL}', CHECK_POLICY = OFF;

USE [${DB_NAME}];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'${LOGIN}')
BEGIN
    CREATE USER [${LOGIN}] FOR LOGIN [${LOGIN}];
    ALTER ROLE db_owner ADD MEMBER [${LOGIN}];
END
"

if [[ "$UPDATE_ENV" == "true" && -f "$ENV_FILE" ]]; then
  new_line="SQL_CONNECTION=\"Server=erp-sqlserver,1433;Database=${DB_NAME};User Id=${LOGIN};Password=${PRODUCTION_DB_PASSWORD};TrustServerCertificate=True;Encrypt=True\""
  if grep -q '^SQL_CONNECTION=' "$ENV_FILE"; then
    tmp="$(mktemp)"
    while IFS= read -r line || [[ -n "$line" ]]; do
      if [[ "$line" =~ ^SQL_CONNECTION= ]]; then
        echo "$new_line"
      else
        echo "$line"
      fi
    done <"$ENV_FILE" >"$tmp"
    mv "$tmp" "$ENV_FILE"
  else
    echo "$new_line" >>"$ENV_FILE"
  fi
  chmod 600 "$ENV_FILE" 2>/dev/null || true
  echo "Updated $ENV_FILE"
fi

echo "Done. medcounter_app -> $DB_NAME on erp-sqlserver"