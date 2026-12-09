#!/usr/bin/env bash
# Configure SQL logins (*_app) on *_Staging databases; sync each product .env SQL_CONNECTION.
#
# Prerequisites:
#   1. sa password in shared/.env matches SQL (reset with mssql-conf set-sa-password if not).
#   2. Set STAGING_DB_PASSWORD to the shared app login password you want.
#
# Usage on VPS:
#   export STAGING_DB_PASSWORD='your-strong-shared-app-password'
#   bash /opt/apps/infrastructure/scripts/configure-staging-sql-logins.sh
#
# Options:
#   UPDATE_ENV=true   (default) rewrite SQL_CONNECTION in each app .env
#   APPS_ROOT=/opt/apps
set -euo pipefail

SQLSERVER_CONTAINER="${SQLSERVER_CONTAINER:-erp-sqlserver}"
APPS_ROOT="${APPS_ROOT:-/opt/apps}"
INFRA_DIR="${INFRA_DIR:-$APPS_ROOT/infrastructure}"
UPDATE_ENV="${UPDATE_ENV:-true}"

: "${STAGING_DB_PASSWORD:?Set STAGING_DB_PASSWORD to the password for medtax_app, martflow_app, medcounter_app}"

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

configure_login() {
  local sa_pw="$1" login="$2" legacy="$3" db_name="$4" app_pw_sql="$5"

  sqlcmd_sa "$sa_pw" -Q "
SET NOCOUNT ON;
IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'${legacy}')
   AND NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'${login}')
    ALTER LOGIN [${legacy}] WITH NAME = [${login}];
IF EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'${login}')
    ALTER LOGIN [${login}] WITH PASSWORD = N'${app_pw_sql}';
ELSE
    CREATE LOGIN [${login}] WITH PASSWORD = N'${app_pw_sql}', CHECK_POLICY = OFF;

USE [${db_name}];
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'${legacy}' AND type = 'S')
   AND NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'${login}')
    ALTER USER [${legacy}] WITH NAME = [${login}];
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'${login}')
BEGIN
    CREATE USER [${login}] FOR LOGIN [${login}];
    ALTER ROLE db_owner ADD MEMBER [${login}];
END
"
}

update_env_sql_connection() {
  local env_file="$1" login="$2" db_name="$3" app_pw="$4"
  [[ -f "$env_file" ]] || { echo "Skip missing $env_file" >&2; return 0; }
  local new_line
  new_line="SQL_CONNECTION=\"Server=erp-sqlserver,1433;Database=${db_name};User Id=${login};Password=${app_pw};TrustServerCertificate=True;Encrypt=True\""
  if grep -q '^SQL_CONNECTION=' "$env_file"; then
    local tmp
    tmp="$(mktemp)"
    while IFS= read -r line || [[ -n "$line" ]]; do
      if [[ "$line" =~ ^SQL_CONNECTION= ]]; then
        echo "$new_line"
      else
        echo "$line"
      fi
    done < "$env_file" >"$tmp"
    mv "$tmp" "$env_file"
  else
    echo "$new_line" >> "$env_file"
  fi
  echo "Updated $env_file"
}

update_env_licensing_sql_connection() {
  local env_file="$1" login="$2" db_name="$3" app_pw="$4"
  [[ -f "$env_file" ]] || return 0
  local new_line
  new_line="LICENSING_SQL_CONNECTION=\"Server=erp-sqlserver,1433;Database=${db_name};User Id=${login};Password=${app_pw};TrustServerCertificate=True;Encrypt=True\""
  if grep -q '^LICENSING_SQL_CONNECTION=' "$env_file"; then
    local tmp
    tmp="$(mktemp)"
    while IFS= read -r line || [[ -n "$line" ]]; do
      if [[ "$line" =~ ^LICENSING_SQL_CONNECTION= ]]; then
        echo "$new_line"
      else
        echo "$line"
      fi
    done < "$env_file" >"$tmp"
    mv "$tmp" "$env_file"
  else
    echo "$new_line" >> "$env_file"
  fi
  echo "Updated LICENSING_SQL_CONNECTION in $env_file"
}

SA_PASSWORD="$(read_sa_password)"
APP_PW_SQL="$(sql_escape "$STAGING_DB_PASSWORD")"

echo "Testing sa login..."
if ! sqlcmd_sa "$SA_PASSWORD" -Q "SELECT 1" -h -1 >/dev/null 2>&1; then
  echo "sa login failed. Reset first:" >&2
  echo "  docker exec -u root -it $SQLSERVER_CONTAINER /opt/mssql/bin/mssql-conf set-sa-password" >&2
  echo "  docker restart $SQLSERVER_CONTAINER" >&2
  echo "  Update $INFRA_DIR/shared/.env MSSQL_SA_PASSWORD, then re-run this script." >&2
  exit 1
fi
echo "sa OK"

echo "Configuring medtax_app -> MedTax_Staging..."
configure_login "$SA_PASSWORD" "medtax_app" "medtax_staging" "MedTax_Staging" "$APP_PW_SQL"

echo "Configuring martflow_app -> MartFlow_Staging..."
configure_login "$SA_PASSWORD" "martflow_app" "martflow_staging" "MartFlow_Staging" "$APP_PW_SQL"

if sqlcmd_sa "$SA_PASSWORD" -Q "SET NOCOUNT ON; IF DB_ID(N'MartFlow_LicensingPortal_Staging') IS NOT NULL SELECT 1" -h -1 2>/dev/null | grep -q '^1'; then
  echo "Configuring martflow_app -> MartFlow_LicensingPortal_Staging..."
  configure_login "$SA_PASSWORD" "martflow_app" "martflow_app" "MartFlow_LicensingPortal_Staging" "$APP_PW_SQL"
else
  echo "Skip MartFlow_LicensingPortal_Staging (run shared/init/03-licensing-databases.sql first)."
fi

echo "Configuring medcounter_app -> MedCounter_Staging..."
configure_login "$SA_PASSWORD" "medcounter_app" "medcounter_staging" "MedCounter_Staging" "$APP_PW_SQL"

if [[ "$UPDATE_ENV" == "true" ]]; then
  update_env_sql_connection "$APPS_ROOT/medtax/.env" "medtax_app" "MedTax_Staging" "$STAGING_DB_PASSWORD"
  update_env_sql_connection "$APPS_ROOT/martflow/.env" "martflow_app" "MartFlow_Staging" "$STAGING_DB_PASSWORD"
  if sqlcmd_sa "$SA_PASSWORD" -Q "SET NOCOUNT ON; IF DB_ID(N'MartFlow_LicensingPortal_Staging') IS NOT NULL SELECT 1" -h -1 2>/dev/null | grep -q '^1'; then
    update_env_licensing_sql_connection "$APPS_ROOT/martflow/.env" "martflow_app" "MartFlow_LicensingPortal_Staging" "$STAGING_DB_PASSWORD"
  fi
  update_env_sql_connection "$APPS_ROOT/medcounter/.env" "medcounter_app" "MedCounter_Staging" "$STAGING_DB_PASSWORD"
fi

echo ""
echo "Verifying logins..."
if [[ -x "$INFRA_DIR/scripts/test-app-db-connections.sh" ]]; then
  VERBOSE=true APPS_ROOT="$APPS_ROOT" bash "$INFRA_DIR/scripts/test-app-db-connections.sh"
else
  echo "Run deploy in each app repo: bash deploy/deploy.sh staging"
fi

cat <<EOF

Done. SQL logins: medtax_app, martflow_app, medcounter_app (databases: *_Staging)
Password: (the STAGING_DB_PASSWORD you set)

Redeploy so containers pick up .env:
  cd $APPS_ROOT/medtax && bash deploy/deploy.sh staging
  cd $APPS_ROOT/martflow && bash deploy/deploy.sh staging
  cd $APPS_ROOT/medcounter && bash deploy/deploy.sh staging

MartFlow licensing portal (after 03-licensing-databases.sql + DNS):
  cd $APPS_ROOT/martflow && bash deploy/deploy-licensing.sh staging
EOF