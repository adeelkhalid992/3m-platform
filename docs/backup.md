# SQL backups (shared VPS)

All three products use **one** `erp-sqlserver` container. Backups are **per database**, stored on the host volume `infrastructure/shared/backups` (mounted as `/backups` inside SQL Server).

| Database | Product script on VPS |
|----------|------------------------|
| `MedTax_Staging` | `/opt/apps/medtax/scripts/backup-database.sh` |
| `MedCounter_Staging` | `/opt/apps/medcounter/scripts/backup-database.sh` |
| `MartFlow_Staging` | `/opt/apps/martflow/scripts/backup-database.sh` |

## Canonical implementation

[`scripts/backup.sh`](../scripts/backup.sh) — accepts `medtax`, `medcounter`, `martflow`, or `all`.

Product scripts set `AMLOGICS_INFRA_DIR` if infrastructure is not at `/opt/apps/infrastructure`, then delegate to that script. They can load `MSSQL_SA_PASSWORD` from `shared/.env` when the variable is not already exported.

## Automation

| Trigger | What runs |
|---------|-----------|
| `/etc/cron.d/erp-backups` (from `setup-vps.sh`) | Nightly `backup.sh all` + weekly `offsite-backup.sh` → Backblaze B2 |
| `deploy/deploy.sh` (each product) | `scripts/backup-database.sh` before compose up (best-effort) |
| GitHub `backup-verify.yml` (platform repo) | Weekly restore smoke test into `BackupVerify` |

Offsite sync is **platform-only** (`scripts/offsite-backup.sh` uploads the whole `shared/backups` folder).

## Manual restore

Use the `.bak` under `shared/backups`. Product rollback notes: `*/database/rollback/README.md`. Weekly CI in `backup-verify.yml` validates that at least one recent backup restores successfully.