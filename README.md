# 3M-Platform (AM Logics shared VPS)

Local folder **`3M-Platform`** — shared hosting for **MedTax**, **MedCounter**, and **MartFlow** (“three products” platform). GitHub remote: **[`3m-platform`](https://github.com/adeelkhalid992/3m-platform)** (separate from any other platform repos you maintain).

Shared hosting and operations on a single Contabo VPS (staging): Traefik, **one shared SQL Server** (`erp-sqlserver`), **one shared Redis** (`erp-redis` with per-product key prefixes), observability (Grafana stack), backups (Backblaze B2), and runbooks.

Each product has its **own GitHub repo and CI/CD**; this repo supplies platform services only (not application deploy jobs).

## Product repos (GitHub: `adeelkhalid992`)

| Product | Repo | VPS clone path |
|---------|------|----------------|
| MedTax (clinic/hospital FBR) | [MedTax](https://github.com/adeelkhalid992/MedTax) | `/opt/apps/medtax` |
| MedCounter (pharmacy SaaS) | [MedCounter](https://github.com/adeelkhalid992/MedCounter) | `/opt/apps/medcounter` |
| MartFlow (retail POS) | [MartFlow](https://github.com/adeelkhalid992/MartFlow) | `/opt/apps/martflow` |
| Platform (this repo) | [3m-platform](https://github.com/adeelkhalid992/3m-platform) | `/opt/apps/infrastructure` |

## Repository layout (this repo)

| Path | Purpose |
|------|---------|
| `traefik/` | Reverse proxy + Let's Encrypt |
| `shared/` | SQL Server, Redis, backup jobs |
| `observability/` | OpenTelemetry collector, Prometheus, Grafana, Loki, Tempo |
| `scripts/` | VPS setup, deploy helpers, backup, rollback |
| `docs/` | Runbooks (DNS, GitHub, secrets, first deploy, [backups](docs/backup.md)) |

MedTax, MartFlow, and MedCounter live in **separate repos**; local workspace map: parent [WORKSPACE.md](../WORKSPACE.md).

## Shared Redis prefixes

All apps use `erp-redis:6379` on VPS. Set `Redis__InstanceName` per product: `MedTax:`, `MedCounter:`, `MartFlow:`.

## Quick start (on VPS)

```bash
sudo mkdir -p /opt/apps/infrastructure && sudo chown $USER:$USER /opt/apps/infrastructure
git clone https://github.com/adeelkhalid992/3m-platform.git /opt/apps/infrastructure

bash /opt/apps/infrastructure/scripts/setup-vps.sh

cp /opt/apps/infrastructure/shared/.env.example /opt/apps/infrastructure/shared/.env
cp /opt/apps/infrastructure/traefik/.env.example /opt/apps/infrastructure/traefik/.env

docker network create erp-proxy 2>/dev/null || true
cd /opt/apps/infrastructure/traefik && docker compose up -d
cd /opt/apps/infrastructure/shared && docker compose up -d
cd /opt/apps/infrastructure/observability && docker compose up -d
```

Clone product repos under `/opt/apps/` — see [docs/first-deploy.md](docs/first-deploy.md).

Licensing / operator hostnames (MartFlow portal, MedCounter platform): [docs/licensing-staging-deploy.md](docs/licensing-staging-deploy.md).

## DNS (staging)

See [docs/dns-config.md](docs/dns-config.md).

## GitHub setup

See [docs/github-setup.md](docs/github-setup.md) and [docs/PUSH_INSTRUCTIONS.md](docs/PUSH_INSTRUCTIONS.md).