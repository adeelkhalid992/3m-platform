# DNS configuration

Point these **A records** to your Contabo VPS public IP:

| Host | Product |
|------|---------|
| `martflow.yourdomain.com` | MartFlow web + API |
| `medcounter.yourdomain.com` | MedCounter tenant app + API |
| `medtax.yourdomain.com` | MedTax web + API |
| `grafana.yourdomain.com` | Observability dashboards |
| `traefik.yourdomain.com` | Traefik dashboard (optional, basic auth) |

Optional: `files.yourdomain.com` — Cloudflare R2 custom domain.

```bash
dig +short medcounter.yourdomain.com
curl -I https://medcounter.yourdomain.com
```

GitHub Actions variables: `MARTFLOW_DOMAIN`, `MEDCOUNTER_DOMAIN`, `MEDTAX_DOMAIN`.