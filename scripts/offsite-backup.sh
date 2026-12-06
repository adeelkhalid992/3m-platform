#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="${ROOT_DIR}/shared/backups"
: "${B2_REMOTE:=b2:erp-backups}"

if ! command -v rclone >/dev/null; then
  echo "rclone not installed. Configure Backblaze B2: rclone config"
  exit 1
fi

month_folder="$(date +%Y-%m)"
rclone copy "$BACKUP_DIR/" "${B2_REMOTE}/${month_folder}/" \
  --transfers 4 \
  --log-file /var/log/erp-rclone.log

echo "Synced backups to ${B2_REMOTE}/${month_folder}/"