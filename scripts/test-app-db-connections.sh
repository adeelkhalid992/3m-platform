#!/usr/bin/env bash
# Test SQL logins for MedTax, MartFlow, MedCounter from each repo's SQL_CONNECTION in .env.
# Does not source .env (avoids bash expansion on secrets). Optional: test sa via shared/.env.
set -euo pipefail

SQLSERVER_CONTAINER="${SQLSERVER_CONTAINER:-erp-sqlserver}"
APPS_ROOT="${APPS_ROOT:-/opt/apps}"
TEST_SA="${TEST_SA:-false}"
VERBOSE="${VERBOSE:-false}"

sql_connection_from_env() {
  local env_file="$1"
  local line val
  if [[ ! -f "$env_file" ]]; then
    echo "missing env file: $env_file" >&2
    return 1
  fi
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ "$line" != SQL_CONNECTION=* ]] && continue
    val="${line#SQL_CONNECTION=}"
    val="${val#"${val%%[![:space:]]*}"}"
    if [[ "$val" =~ ^\"(.*)\"$ ]]; then val="${BASH_REMATCH[1]}"; fi
    if [[ "$val" =~ ^\'(.*)\'$ ]]; then val="${BASH_REMATCH[1]}"; fi
    printf '%s' "$val"
    return 0
  done < "$env_file"
  echo "SQL_CONNECTION not found in $env_file" >&2
  return 1
}

parse_conn_field() {
  local conn="$1"
  local field="$2"
  local part
  IFS=';' read -ra parts <<< "$conn"
  for part in "${parts[@]}"; do
    part="${part#"${part%%[![:space:]]*}"}"
    if [[ "$part" == "$field="* ]]; then
      echo "${part#"$field="}"
      return 0
    fi
  done
  return 1
}

test_login() {
  local app_label="$1"
  local database="$2"
  local user="$3"
  local password="$4"

  printf '%-12s user=%-16s db=%-22s ... ' "$app_label" "$user" "$database"
  local errf
  errf="$(mktemp)"
  if docker exec "$SQLSERVER_CONTAINER" /opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U "$user" -P "$password" -d "$database" -C -b \
    -Q 'SET NOCOUNT ON; SELECT 1;' -h -1 >/dev/null 2>"$errf"; then
    echo 'OK'
    rm -f "$errf"
    return 0
  fi
  echo 'FAILED'
  if [[ "$VERBOSE" == "true" || "$VERBOSE" == "1" ]]; then
    sed 's/Password=.*/Password=***/' "$errf" >&2 || cat "$errf" >&2
  fi
  rm -f "$errf"
  return 1
}

test_app_env() {
  local app_label="$1"
  local env_path="$2"
  local conn db user pass

  conn="$(sql_connection_from_env "$env_path")" || return 1
  db="$(parse_conn_field "$conn" Database)" || { echo "$app_label: could not parse Database" >&2; return 1; }
  user="$(parse_conn_field "$conn" "User Id")" || user="$(parse_conn_field "$conn" "User ID")" || {
    echo "$app_label: could not parse User Id" >&2
    return 1
  }
  pass="$(parse_conn_field "$conn" Password)" || { echo "$app_label: could not parse Password" >&2; return 1; }

  test_login "$app_label" "$db" "$user" "$pass"
}

failures=0

echo "=== App database logins (from each product .env SQL_CONNECTION) ==="
test_app_env MedTax    "$APPS_ROOT/medtax/.env"    || failures=$((failures + 1))
test_app_env MartFlow  "$APPS_ROOT/martflow/.env"  || failures=$((failures + 1))
test_app_env MedCounter "$APPS_ROOT/medcounter/.env" || failures=$((failures + 1))

if [[ "$TEST_SA" == "true" || "$TEST_SA" == "1" ]]; then
  echo ""
  echo "=== SA login (from infrastructure shared/.env) ==="
  sa_env="$APPS_ROOT/infrastructure/shared/.env"
  if [[ -f "$sa_env" ]]; then
    sa_pass="$(grep -E '^MSSQL_SA_PASSWORD=' "$sa_env" | head -1 | cut -d= -f2- | tr -d '\r' | sed -e 's/^"//' -e 's/"$//' -e "s/^'//" -e "s/'$//")"
    test_login "sa" "master" "sa" "$sa_pass" || failures=$((failures + 1))
  else
    echo "SKIP sa (no $sa_env)"
  fi
fi

echo ""
if [[ "$failures" -eq 0 ]]; then
  echo "All tested logins succeeded."
  exit 0
fi
echo "$failures test(s) failed."
exit 1