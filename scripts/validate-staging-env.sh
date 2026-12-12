#!/usr/bin/env bash
# Sanity-check platform .env files on the VPS before recreating Traefik/Grafana.
set -euo pipefail

INFRA="${INFRA:-/opt/apps/infrastructure}"
FAIL=0

warn() { echo "WARN: $*" >&2; FAIL=1; }
ok() { echo "OK: $*"; }

validate_email() {
  local val="$1"
  [[ "$val" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]]
}

trim_env_val() {
  local line="$1"
  local val="${line#*=}"
  val="${val#"${val%%[![:space:]]*}"}"
  val="${val%"${val##*[![:space:]]}"}"
  if [[ "$val" =~ ^\"(.*)\"$ ]]; then val="${BASH_REMATCH[1]}"; fi
  if [[ "$val" =~ ^\'(.*)\'$ ]]; then val="${BASH_REMATCH[1]}"; fi
  printf '%s' "$val"
}

read_env_key() {
  local file="$1" key="$2"
  local line val
  [[ -f "$file" ]] || return 1
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ "$line" != "${key}="* ]] && continue
    trim_env_val "$line"
    return 0
  done < "$file"
  return 1
}

traefik_env="$INFRA/traefik/.env"
obs_env="$INFRA/observability/.env"

if [[ ! -f "$traefik_env" ]]; then
  warn "missing $traefik_env"
else
  acme="$(read_env_key "$traefik_env" ACME_EMAIL || true)"
  if [[ -z "${acme:-}" ]] || ! validate_email "${acme:-}"; then
    warn "ACME_EMAIL must be a real email in $traefik_env (got: ${acme:-<empty>})"
  else
    ok "ACME_EMAIL=$acme"
  fi

  dash_domain="$(read_env_key "$traefik_env" TRAEFIK_DASHBOARD_DOMAIN || true)"
  if [[ -z "${dash_domain:-}" ]] || [[ "$dash_domain" == traefik.amlogics.com ]] || [[ "$dash_domain" != *staging* && "${REQUIRE_STAGING_HOSTNAMES:-true}" == true ]]; then
    warn "TRAEFIK_DASHBOARD_DOMAIN should be your DNS name (e.g. traefik3m-staging.amlogics.com), got: ${dash_domain:-<empty>}"
  else
    ok "TRAEFIK_DASHBOARD_DOMAIN=$dash_domain"
  fi

  dash_users="$(read_env_key "$traefik_env" TRAEFIK_DASHBOARD_USERS || true)"
  if [[ -n "${dash_users:-}" ]] && [[ "$dash_users" == \#* ]]; then
    warn "TRAEFIK_DASHBOARD_USERS looks like a comment line — set to blank or htpasswd (basic auth uses docker-compose.auth.yml)"
    echo "  Fix: sed -i 's/^TRAEFIK_DASHBOARD_USERS=.*/TRAEFIK_DASHBOARD_USERS=/' $traefik_env" >&2
  elif [[ -n "${dash_users:-}" ]]; then
    ok "TRAEFIK_DASHBOARD_USERS set (use docker-compose.auth.yml)"
  else
    ok "TRAEFIK_DASHBOARD_USERS empty (dashboard without basic auth)"
  fi
fi

if [[ ! -f "$obs_env" ]]; then
  warn "missing $obs_env"
else
  gf_domain="$(read_env_key "$obs_env" GRAFANA_DOMAIN || true)"
  if [[ -z "${gf_domain:-}" ]] || [[ "$gf_domain" == grafana.amlogics.com ]]; then
    warn "GRAFANA_DOMAIN should match DNS (e.g. grafana3m-staging.amlogics.com), got: ${gf_domain:-<empty>}"
  else
    ok "GRAFANA_DOMAIN=$gf_domain"
  fi
fi

check_staging_product_host() {
  local var_name="$1"
  local dom="$2"
  local prod_example="$3"
  local staging_example="$4"
  local norm="${dom,,}"
  norm="${norm#https://}"
  norm="${norm#http://}"
  norm="${norm%%/*}"
  if [[ -z "$norm" ]]; then
    warn "$var_name missing"
    return
  fi
  if [[ "$norm" == "$prod_example" ]]; then
    warn "$var_name=$dom is production; use $staging_example on staging VPS"
    return
  fi
  if [[ "$norm" == *amlogics.com ]] && [[ "$norm" != *-staging.* ]]; then
    warn "$var_name=$dom — staging *.amlogics.com hosts should include -staging (e.g. $staging_example)"
    return
  fi
  ok "$var_name=$dom"
}

for app in medtax martflow medcounter; do
  app_env="$INFRA/../$app/.env"
  app_env="$(cd "$(dirname "$app_env")" 2>/dev/null && pwd)/$(basename "$app_env")" || app_env="/opt/apps/$app/.env"
  if [[ -f "$app_env" ]]; then
    case "$app" in
      medtax)
        dom="$(read_env_key "$app_env" MEDTAX_DOMAIN || true)"
        check_staging_product_host MEDTAX_DOMAIN "${dom:-}" "medtax.amlogics.com" "medtax-staging.amlogics.com"
        ;;
      martflow)
        dom="$(read_env_key "$app_env" MARTFLOW_DOMAIN || true)"
        check_staging_product_host MARTFLOW_DOMAIN "${dom:-}" "martflow.amlogics.com" "martflow-staging.amlogics.com"
        lic="$(read_env_key "$app_env" MARTFLOW_LICENSING_DOMAIN || true)"
        check_staging_product_host MARTFLOW_LICENSING_DOMAIN "${lic:-}" "martflow-licensing.amlogics.com" "martflow-licensing-staging.amlogics.com"
        ;;
      medcounter)
        dom="$(read_env_key "$app_env" MEDCOUNTER_DOMAIN || true)"
        check_staging_product_host MEDCOUNTER_DOMAIN "${dom:-}" "medcounter.amlogics.com" "medcounter-staging.amlogics.com"
        plat="$(read_env_key "$app_env" MEDCOUNTER_PLATFORM_DOMAIN || true)"
        check_staging_product_host MEDCOUNTER_PLATFORM_DOMAIN "${plat:-}" "medcounter-platform.amlogics.com" "medcounter-platform-staging.amlogics.com"
        ;;
    esac
  fi
done

if [[ "$FAIL" -ne 0 ]]; then
  echo "" >&2
  echo "Fix .env files, then:" >&2
  echo "  cd $INFRA/traefik && docker compose up -d --force-recreate traefik" >&2
  echo "  cd $INFRA/observability && docker compose up -d --force-recreate grafana" >&2
  exit 1
fi

echo "All checks passed. Recreate traefik/grafana if you changed .env."