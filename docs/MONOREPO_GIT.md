# Workspace vs this repository

This GitHub repository (`amlogics-platform`) contains **only** shared VPS infrastructure (Traefik, SQL, Redis, observability, platform scripts). The local clone folder is named **`3M-Platform`** (three-product platform).

Application code is **not** included. In the AM Logics local workspace, products sit in sibling folders:

| Sibling folder | GitHub repo |
|----------------|-------------|
| `../1-MedTax/` | `MedTax` |
| `../2-MartFlow/` | `MartFlow` |
| `../3-MedCounter/` | `MedCounter` |

See `WORKSPACE.md` at the workspace parent when developing from the combined tree.

## CI and backups

- **This repo**: [`.github/workflows/backup-verify.yml`](../.github/workflows/backup-verify.yml) — weekly restore smoke test on `shared/backups/`.
- **Product repos**: build/test/deploy workflows at each product repo root.

Backups: [`scripts/backup.sh`](../scripts/backup.sh) on the VPS; each product ships `scripts/backup-database.sh` that delegates here.