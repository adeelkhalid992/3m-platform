# First end-to-end deploy (staging)

## Prerequisites

- Contabo VPS L provisioned, `setup-vps.sh` executed
- DNS records pointing to VPS
- Four GitHub repos: `3m-platform`, `medtax`, `medcounter`, `martflow`
- Self-hosted runner online (`install-github-runner.sh`)

## 1. Platform stacks

```bash
cd /opt/apps/infrastructure/traefik && cp .env.example .env && nano .env
touch acme.json && chmod 600 acme.json
# TRAEFIK_DASHBOARD_USERS= must be blank or htpasswd — never a comment line.
bash /opt/apps/infrastructure/scripts/validate-staging-env.sh
docker compose up -d
# Optional dashboard basic auth:
# docker compose -f docker-compose.yml -f docker-compose.auth.yml up -d --force-recreate traefik

cd /opt/apps/infrastructure/shared && cp .env.example .env && nano .env
mkdir -p backups
sudo chown 10001:10001 backups
docker compose up -d

docker exec -it erp-sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C \
  -i /docker-entrypoint-initdb.d/01-create-databases.sql

cd /opt/apps/infrastructure/observability && cp .env.example .env && nano .env
docker compose up -d
```

Platform provides **`erp-sqlserver`** and **`erp-redis`** only — product CI must not restart them.

## 2. Clone application repos

```bash
cd /opt/apps
git clone https://github.com/adeelkhalid992/MartFlow.git martflow
git clone https://github.com/adeelkhalid992/MedCounter.git medcounter
git clone https://github.com/adeelkhalid992/MedTax.git medtax
```

## 3. Per-app environment

Copy `.env.example` → `.env` in each product root.

- `SQL_CONNECTION=Server=erp-sqlserver,1433;Database=...`
- `ConnectionStrings__Redis=erp-redis:6379`
- `Redis__InstanceName` = `MedTax:` | `MedCounter:` | `MartFlow:`
- `OTLP_ENDPOINT=http://erp-otel-collector:4317`

## 4. Deploy (per-product CI or manual)

```bash
cd /opt/apps/martflow && ./deploy/deploy.sh staging
cd /opt/apps/medcounter && ./deploy/deploy.sh staging
cd /opt/apps/medtax && ./deploy/deploy.sh staging
```

## 5. Licensing & operator apps (optional)

Per-product **subscription / operator** UIs are separate from counter/clinic apps. See [licensing-staging-deploy.md](licensing-staging-deploy.md).

```bash
# SQL: shared/init/03-licensing-databases.sql on erp-sqlserver
cd /opt/apps/martflow && ./deploy/deploy-licensing.sh staging
# MedCounter platform ships with ./deploy/deploy.sh when MEDCOUNTER_PLATFORM_DOMAIN is set
```

## 6. Verify

| URL | Check |
|-----|-------|
| `https://martflow.yourdomain.com/health` | 200 |
| `https://martflow-licensing.yourdomain.com/health` | licensing portal OK |
| `https://medcounter.yourdomain.com/health` | 200 |
| `https://medcounter-platform.yourdomain.com/` | platform login |
| `https://medtax.yourdomain.com/health` | 200 |
| `https://grafana.yourdomain.com` | Login |

## 7. Backup test

Per-product wrappers (use after `chmod +x` on first deploy):

```bash
/opt/apps/medtax/scripts/backup-database.sh
/opt/apps/medcounter/scripts/backup-database.sh
/opt/apps/martflow/scripts/backup-database.sh
```

Or all databases from infrastructure:

```bash
/opt/apps/infrastructure/scripts/backup.sh all
/opt/apps/infrastructure/scripts/offsite-backup.sh
```

Host cron from `setup-vps.sh` runs `backup.sh all` nightly and offsite sync weekly. Deploy scripts call each repo’s `scripts/backup-database.sh` before rolling containers when `MSSQL_SA_PASSWORD` is set.