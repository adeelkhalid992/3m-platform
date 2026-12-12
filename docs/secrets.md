# Secrets management

## Never commit

- `.env` files on VPS
- `traefik/acme.json` after certificates are issued (gitignored)
- Database passwords, JWT keys, R2 keys, B2 keys

## GitHub Secrets (per application repo)

| Secret | Description |
|--------|-------------|
| `SQL_CONNECTION` | Full ADO.NET connection string for staging DB |
| `JWT_SIGNING_KEY` | Symmetric key for JWT |
| `SLACK_WEBHOOK_URL` | Deployment notifications |
| `SNYK_TOKEN` | Optional security scanning |

## GitHub Environments

| Environment | Branch | Protection |
|-------------|--------|------------|
| `staging` | `develop` | Optional reviewers |
| `production` | `main` | Required reviewers |

## VPS files

| Path | Contents |
|------|----------|
| `/opt/apps/infrastructure/shared/.env` | `MSSQL_SA_PASSWORD`, `B2_REMOTE` |
| `/opt/apps/infrastructure/traefik/.env` | `ACME_EMAIL`, `PRIMARY_DOMAIN`, basic auth hash |
| `/opt/apps/infrastructure/observability/.env` | Grafana admin password |
| `/opt/apps/{medtax,martflow,medcounter}/.env` | `SQL_CONNECTION` → `erp-sqlserver`, `Redis__InstanceName`, R2, OTLP |

## GitHub Variables (per product repo)

Set on **Environment `staging`** (not bare production hostnames). Examples for amlogics.com:

| Variable | Staging value |
|----------|----------------|
| `MARTFLOW_DOMAIN` | `martflow-staging.amlogics.com` |
| `MARTFLOW_LICENSING_DOMAIN` | `martflow-licensing-staging.amlogics.com` |
| `MEDCOUNTER_DOMAIN` | `medcounter-staging.amlogics.com` |
| `MEDCOUNTER_PLATFORM_DOMAIN` | `medcounter-platform-staging.amlogics.com` |
| `MEDTAX_DOMAIN` | `medtax-staging.amlogics.com` |

Production cutover uses Environment `production` with non-`-staging` hosts when those stacks exist.

## Rotation

| Secret | Suggested cadence |
|--------|-------------------|
| DB app passwords | 90 days |
| JWT signing key | 180 days (dual-key window) |
| R2/B2 keys | On compromise or yearly |

## Backblaze B2 (existing account)

```bash
rclone config
# name: b2
# type: b2
# account: <keyID>
# key: <applicationKey>
```

Set in `shared/.env`: `B2_REMOTE=b2:your-bucket-name`

## Cloudflare R2 (attachments)

See [r2-storage.md](r2-storage.md). Configure per-app `.env.example` in each repository.