# DNS configuration

Point these **A records** to your Contabo VPS public IP:

| Host | Product |
|------|---------|
| `martflow-staging.yourdomain.com` | MartFlow — set `MARTFLOW_DOMAIN` in app `.env` |
| `medcounter-staging.yourdomain.com` | MedCounter — set `MEDCOUNTER_DOMAIN` |
| `medtax-staging.yourdomain.com` | MedTax — set `MEDTAX_DOMAIN` |
| `grafana3m-staging.yourdomain.com` | Grafana — `GRAFANA_DOMAIN` in observability `.env` |
| `traefik3m-staging.yourdomain.com` | Traefik — `TRAEFIK_DASHBOARD_DOMAIN` in traefik `.env` |

Optional: `files.yourdomain.com` — Cloudflare R2 custom domain.

```bash
dig +short medcounter.yourdomain.com
curl -I https://medcounter.yourdomain.com
```

GitHub Actions variables: `MARTFLOW_DOMAIN`, `MEDCOUNTER_DOMAIN`, `MEDTAX_DOMAIN`.