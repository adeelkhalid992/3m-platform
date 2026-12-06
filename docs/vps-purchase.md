# Purchase staging VPS (Contabo)

## Recommended plan

| Item | Value |
|------|-------|
| Provider | Contabo (existing account) |
| Plan | **VPS L** — 8 vCPU, 30 GB RAM, 800 GB SSD |
| Region | EU (Germany) — acceptable for staging/POC |
| OS | Ubuntu 24.04 LTS |
| Est. cost | ~€18 / month |

## Checklist

- [ ] Order VPS L in Contabo panel
- [ ] Select Ubuntu 24.04
- [ ] Add SSH public key (password auth disabled)
- [ ] Note public IPv4 for DNS
- [ ] Enable automatic backups in Contabo if offered (optional; we also use B2)

## Production later

When real users in Pakistan need low latency, provision **Vultr/Linode Mumbai** and reuse the same `amlogics-platform` compose + app deploy patterns.