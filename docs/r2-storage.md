# Cloudflare R2 (attachments)

R2 is S3-compatible. Use a **single bucket** with per-product prefixes:

```
your-erp-bucket/
├── martflow/
├── medcounter/
└── medtax/
```

## Environment variables (each app `.env`)

```bash
Storage__Provider=CloudflareR2
Storage__R2__AccountId=
Storage__R2__AccessKeyId=
Storage__R2__SecretAccessKey=
Storage__R2__Bucket=your-erp-bucket
Storage__R2__PublicBaseUrl=https://files.yourdomain.com
```

## MartFlow / MedCounter / MedTax

Register storage when `Storage:Provider=CloudflareR2` and R2 settings are present (S3-compatible API).

## Custom domain

Cloudflare Dashboard → R2 → bucket → **Custom Domains** → `files.yourdomain.com`.