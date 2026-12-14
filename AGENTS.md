# 3M-Platform — Agent Guide

## What is 3M-Platform?

**Shared infrastructure and observability** for the AM-Logics ERP suite (MedTax, MartFlow, MedCounter). Provides deployment configs, monitoring dashboards, and cross-cutting scripts.

## Components

| Folder | Purpose |
|--------|---------|
| `shared/` | Shared libraries, DTOs, utilities |
| `traefik/` | Reverse proxy configuration |
| `observability/` | Grafana dashboards, Prometheus rules |
| `scripts/` | Deployment and maintenance scripts |
| `.github/` | CI/CD workflows |
| `docs/` | Platform-level documentation |

## Infrastructure Stack

- **Reverse Proxy**: Traefik with automatic SSL
- **Metrics**: Prometheus + Grafana
- **Logging**: Seq / Loki
- **Cache**: Redis
- **Database**: SQL Server (per-tenant)
- **Queue**: Hangfire / outbox pattern

## Commands

```powershell
# Deploy infrastructure
docker compose -f docker-compose.infra.yml up -d

# View logs
docker logs -f seq

# Scripts
./scripts/backup-databases.ps1
./scripts/health-check.ps1
```

## Cross-Cutting Concerns

1. **Multi-tenancy**: Tenant ID in JWT claims and headers
2. **Observability**: All services emit OpenTelemetry traces
3. **Health checks**: `/health` endpoint on every service
4. **Secrets**: Azure Key Vault / environment variables
5. **SSL**: Traefik handles certificates via Let's Encrypt

## Docs

- `docs/deployment/` — Infrastructure setup guides
- `docs/monitoring/` — Dashboard and alert configuration
- `docs/runbooks/` — Operational procedures
