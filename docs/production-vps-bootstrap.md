# Production VPS bootstrap (MedCounter + Docker SQL)

Use after the VPS is provisioned (e.g. 6 vCPU / 12 GB). **Staging VPS is untouched.**

## 1. Root: bootstrap host

SSH as **root** (provider console or initial password). Copy this monorepo or clone `3M-Platform` to `/tmp` and run:

```bash
cd /tmp/Erp-Infrastructure-Main/3M-Platform   # or your clone path
sudo bash scripts/setup-vps.sh
sudo DEPLOY_USER=deploy DEPLOY_PUBKEY_FILE=/root/.ssh/authorized_keys \
  bash scripts/setup-deploy-user.sh
```

If your laptop key is not on the server yet, from **Windows** (PowerShell):

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh root@YOUR_VPS_IP "mkdir -p /root/.ssh && cat >> /root/.ssh/authorized_keys"
```

Then re-run `setup-deploy-user.sh` with `DEPLOY_PUBKEY_FILE=/root/.ssh/authorized_keys`, or paste the same key into `/home/deploy/.ssh/authorized_keys`.

**From here on, use the `deploy` user:**

```bash
ssh deploy@YOUR_VPS_IP
```

## 2. Clone layout under `/opt/apps`

GitHub **does not accept account passwords** for `git clone` / `git pull`. Use one of:

| Method | Best for |
|--------|----------|
| **A. Deploy key (SSH)** | Production VPS — read-only clone (recommended) |
| **B. Fine-grained PAT** | HTTPS clone; token as password |
| **C. `scp` / `rsync` from your PC** | No GitHub on server yet; push to GitHub later |

### A. Deploy key (recommended)

On the VPS as **`deploy`**:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/github_deploy -N "" -C "vps-medcounter-prod"
cat ~/.ssh/github_deploy.pub
```

1. GitHub → repo **Settings → Deploy keys → Add deploy key**  
2. Paste the `.pub` line; enable **Allow write access** only if the runner must `git fetch` without extra setup (read-only is enough for manual deploy).  
3. Repeat for each repo you clone (`3m-platform`, `MedCounter`), **or** use one org deploy key if your host allows it.

```bash
cat >> ~/.ssh/config <<'EOF'
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/github_deploy
  IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config

mkdir -p /opt/apps && cd /opt/apps
GIT_SSH_COMMAND='ssh -i ~/.ssh/github_deploy -o IdentitiesOnly=yes' \
  git clone git@github.com:adeelkhalid992/3m-platform.git infrastructure
GIT_SSH_COMMAND='ssh -i ~/.ssh/github_deploy -o IdentitiesOnly=yes' \
  git clone git@github.com:adeelkhalid992/MedCounter.git medcounter
```

Test: `ssh -T git@github.com` → “Hi …! You've successfully authenticated…”

### B. Personal access token (HTTPS)

GitHub → **Settings → Developer settings → Fine-grained tokens** (repo contents: read).

```bash
git clone https://github.com/adeelkhalid992/3m-platform.git infrastructure
# Username: your-github-username
# Password: paste the token (not your GitHub password)
```

Or one-shot (token visible in shell history — use deploy key instead if possible):

```bash
git clone https://YOUR_GITHUB_USERNAME:YOUR_TOKEN@github.com/adeelkhalid992/MedCounter.git medcounter
```

### C. Copy from your laptop (no GitHub auth on VPS)

PowerShell on Windows (repo paths on your machine):

```powershell
scp -r "d:\Etc\4----- AM-Logics-Projects\Erp-Infrastructure-Main\3M-Platform" deploy@YOUR_VPS_IP:/opt/apps/infrastructure
scp -r "d:\Etc\4----- AM-Logics-Projects\Erp-Infrastructure-Main\3-MedCounter" deploy@YOUR_VPS_IP:/opt/apps/medcounter
```

Then on VPS: `chmod +x /opt/apps/infrastructure/scripts/*.sh`

### Layout (after clone or copy)

```bash
ls -la /opt/apps/infrastructure /opt/apps/medcounter
```

## 3. Platform: Traefik + SQL

```bash
cd /opt/apps/infrastructure/traefik
cp .env.example .env
nano .env   # ACME_EMAIL, TRAEFIK_DASHBOARD_DOMAIN (optional)
touch acme.json && chmod 600 acme.json
docker compose up -d

cd /opt/apps/infrastructure/shared
cp .env.example .env
nano .env   # MSSQL_SA_PASSWORD — strong, unique for production
```

On **12 GB RAM**, add to `shared/.env`:

```env
MSSQL_MEMORY_LIMIT=5G
```

```bash
docker compose up -d sqlserver
# Wait until healthy
docker exec erp-sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P 'YOUR_SA_PASSWORD' -C -Q "SELECT 1"
```

Skip `redis` service unless you need it later: `docker compose up -d sqlserver` only starts SQL.

Production DB + login:

```bash
export PRODUCTION_DB_PASSWORD='choose-a-strong-app-password'
bash /opt/apps/infrastructure/scripts/configure-production-medcounter-sql.sh
```

(Creates `MedCounter` DB; updates `.env.production` when that file exists.)

## 4. MedCounter env + deploy

```bash
cd /opt/apps/medcounter
cp .env.production.example .env.production
nano .env.production
# MEDCOUNTER_API_DOMAIN, JWT, Security__TenantDataKeyBase64, Cors origins, etc.
chmod 600 .env.production

# If SQL script did not run yet, set SQL_CONNECTION manually, then:
bash deploy/deploy.sh production
```

## 5. GitHub Actions runner (optional, after manual deploy works)

On GitHub: **Settings → Actions → Runners → New self-hosted runner** — copy registration token.

```bash
export RUNNER_URL="https://github.com/YOUR_ORG/YOUR_REPO"
export RUNNER_TOKEN="..."
export RUNNER_NAME="medcounter-production"
export RUNNER_LABELS="self-hosted,linux,production"
export RUNNER_USER=deploy
bash /opt/apps/infrastructure/scripts/install-github-runner.sh
```

See [production-deploy.md](../../3-MedCounter/docs/runbooks/production-deploy.md) for CDN, validation, and DNS.