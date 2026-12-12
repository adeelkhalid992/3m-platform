# DNS configuration

Point these **A records** to your Contabo VPS public IP:

| Host | Product |
|------|---------|
| `martflow-staging.yourdomain.com` | MartFlow counter — `MARTFLOW_DOMAIN` |
| `martflow-licensing-staging.yourdomain.com` | MartFlow licensing portal — `MARTFLOW_LICENSING_DOMAIN` |
| `medcounter-staging.yourdomain.com` | MedCounter tenant (POS/admin) — `MEDCOUNTER_DOMAIN` |
| `medcounter-platform-staging.yourdomain.com` | MedCounter operator portal — `MEDCOUNTER_PLATFORM_DOMAIN` |
| `medtax-staging.yourdomain.com` | MedTax clinic app — `MEDTAX_DOMAIN` |
| `medtax-licensing-staging.yourdomain.com` | *(planned)* MedTax operator — not deployed yet |
| `grafana3m-staging.yourdomain.com` | Grafana — `GRAFANA_DOMAIN` in observability `.env` |
| `traefik3m-staging.yourdomain.com` | Traefik — `TRAEFIK_DASHBOARD_DOMAIN` in traefik `.env` |

Optional: `files.yourdomain.com` — Cloudflare R2 custom domain.

```bash
dig +short medcounter.yourdomain.com
curl -I https://medcounter.yourdomain.com
```

GitHub **Environment `staging`** variables (per product repo) must use **staging** DNS names, not production:

| Variable | Staging (amlogics.com) | Production (future) |
|----------|------------------------|---------------------|
| `MARTFLOW_DOMAIN` | `martflow-staging.amlogics.com` | `martflow.amlogics.com` |
| `MARTFLOW_LICENSING_DOMAIN` | `martflow-licensing-staging.amlogics.com` | `martflow-licensing.amlogics.com` |
| `MEDCOUNTER_DOMAIN` | `medcounter-staging.amlogics.com` | `medcounter.amlogics.com` |
| `MEDCOUNTER_PLATFORM_DOMAIN` | `medcounter-platform-staging.amlogics.com` | `medcounter-platform.amlogics.com` |
| `MEDTAX_DOMAIN` | `medtax-staging.amlogics.com` | `medtax.amlogics.com` |

VPS `/opt/apps/{product}/.env` should use the same hostnames. `validate-staging-env.sh` warns on production hosts.

Licensing/operator deploy: [licensing-staging-deploy.md](licensing-staging-deploy.md).