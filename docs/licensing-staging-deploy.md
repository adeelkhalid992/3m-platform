# Licensing & operator apps on staging (3M VPS)

Customer-facing apps and **operator/licensing** surfaces are **separate deploys** per product. **3M-Platform** only provides Traefik, SQL, Redis, and observability — not these UIs.

## DNS (Cloudflare → Contabo)

| Host | Service | Env variable (product `.env`) |
|------|---------|-------------------------------|
| `martflow-staging.amlogics.com` | MartFlow counter (existing) | `MARTFLOW_DOMAIN` |
| `martflow-licensing-staging.amlogics.com` | MartFlow **Licensing Portal** | `MARTFLOW_LICENSING_DOMAIN` |
| `medcounter-staging.amlogics.com` | MedCounter tenant (POS + admin) | `MEDCOUNTER_DOMAIN` |
| `medcounter-platform-staging.amlogics.com` | MedCounter **Platform Operator** | `MEDCOUNTER_PLATFORM_DOMAIN` |
| `medtax-staging.amlogics.com` | MedTax clinic app (existing) | `MEDTAX_DOMAIN` |
| `medtax-licensing-staging.amlogics.com` | **Planned** MedTax operator portal | *(not implemented yet)* |

Use grey-cloud briefly for Let’s Encrypt if needed, then orange + Full (strict) like other staging hosts.

## Topology

```text
                    ┌──────────────── Traefik (erp-proxy) ────────────────┐
                    │                                                  │
martflow-staging ───┼──► martflow-web ──► martflow-api ──► MartFlow_Staging
martflow-licensing ─┼──► martflow-licensing (API+UI) ────► MartFlow_LicensingPortal_Staging

medcounter-staging ─┼──► medcounter-web (tenant) ──proxy──► medcounter-api ──► MedCounter_Staging
medcounter-platform ┼──► medcounter-platform-web ──proxy──► same medcounter-api (/api/v1/platform/*)

medtax-staging ─────┼──► medtax-web ──► medtax-api ──► MedTax_Staging
```

- **MartFlow licensing:** single container (Kestrel serves React static + `/api/v1/*`). Separate SQL database, same `martflow_app` login.
- **MedCounter platform:** static nginx container; **same** `medcounter-api` as the tenant app. API CORS must allow **both** tenant and platform origins.
- **MedTax:** multi-tenant SaaS in the main app today; a dedicated licensing host is a **future** repo/deploy (mirror MartFlow portal or MedCounter platform).

## One-time SQL

After `01-create-databases.sql`, create the licensing database:

```bash
docker exec -it erp-sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C \
  -i /docker-entrypoint-initdb.d/03-licensing-databases.sql
```

Or copy [`shared/init/03-licensing-databases.sql`](../shared/init/03-licensing-databases.sql) and run from the host.

`configure-staging-sql-logins.sh` grants `martflow_app` on `MartFlow_LicensingPortal_Staging` and can write `LICENSING_SQL_CONNECTION` into `/opt/apps/martflow/.env`.

## Deploy commands (VPS)

Platform infra (unchanged):

```bash
# /opt/apps/infrastructure — traefik, shared, observability
```

Customer apps (unchanged):

```bash
cd /opt/apps/martflow && ./deploy/deploy.sh staging
cd /opt/apps/medcounter && ./deploy/deploy.sh staging
cd /opt/apps/medtax && ./deploy/deploy.sh staging
```

**MartFlow licensing portal** (after `martflow` API is healthy at least once for POS DB migrations):

```bash
cd /opt/apps/martflow
# .env: MARTFLOW_LICENSING_DOMAIN, LICENSING_SQL_CONNECTION, LICENSING_WEBHOOK_SECRET (optional)
./deploy/deploy-licensing.sh staging
```

**MedCounter platform** is built with the main MedCounter deploy once `MEDCOUNTER_PLATFORM_DOMAIN` is set in `.env`:

```bash
cd /opt/apps/medcounter
# .env: MEDCOUNTER_PLATFORM_DOMAIN=https host only — hostname without scheme in compose
./deploy/deploy.sh staging
```

Recreate **medcounter-api** after adding platform CORS so browsers on the platform host can call the API.

## Verify

| URL | Expected |
|-----|----------|
| `https://martflow-licensing-staging…/health` | `{"status":"ok","app":"licensing-portal",…}` |
| `https://martflow-licensing-staging…/` | Licensing admin UI |
| `https://medcounter-platform-staging…/` | Platform login (seed `platform.admin` in MedCounter DB) |
| `https://medcounter-staging…/health` | Tenant app healthy |

## Provision flow (MartFlow)

1. Open licensing host → onboard tenant → activate → **Download POS provision SQL**.
2. Apply SQL to **`MartFlow_Staging`** (not the licensing DB).
3. Login on **`martflow-staging`** with exported tenant/store/PIN.

See MartFlow [licensing-pos-provision.md](https://github.com/adeelkhalid992/MartFlow/blob/main/docs/licensing-pos-provision.md) and [pilot-runbook.md](https://github.com/adeelkhalid992/MartFlow/blob/main/docs/pilot-runbook.md) Path B.

## MedCounter operator flow

1. Sign in on **platform** host (`platform.billing.manage` / `platform.tenants.manage`).
2. **Register tenant** → owner uses **tenant** host Admin → create outlet → POS login.

See MedCounter `docs/user-guides/platform-operator-guide.md`.

## MedTax (planned)

When added: separate hostname + compose service (or `licensing-portal`-style stack in MedTax repo), `MedTax_Licensing_Staging` or shared operator schema, provision SQL into `MedTax_Staging`. Until then, use migrations/seed and tenant **Users** in the main MedTax web app.