#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID:-}" -ne 0 ]]; then
  echo "Run as root: sudo bash scripts/setup-vps.sh"
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y ca-certificates curl gnupg ufw rclone cron git

# Docker Engine + Compose plugin
if ! command -v docker >/dev/null; then
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc
  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "${VERSION_CODENAME}") stable" \
    | tee /etc/apt/sources.list.d/docker.list >/dev/null
  apt-get update -y
  apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi

systemctl enable docker
systemctl start docker

# Firewall
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

mkdir -p /opt/apps
docker network create erp-proxy 2>/dev/null || true

# Backup cron (host)
cat >/etc/cron.d/erp-backups <<'CRON'
0 2 * * * root MSSQL_SA_PASSWORD=$(grep MSSQL_SA_PASSWORD /opt/apps/infrastructure/shared/.env | cut -d= -f2-) /opt/apps/infrastructure/scripts/backup.sh all >> /var/log/erp-backup.log 2>&1
0 3 * * 0 root /opt/apps/infrastructure/scripts/offsite-backup.sh >> /var/log/erp-offsite-backup.log 2>&1
CRON

chmod 644 /etc/cron.d/erp-backups

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
chmod +x "${SCRIPT_DIR}"/*.sh 2>/dev/null || true

echo "VPS bootstrap complete. Configure .env files and start compose stacks."