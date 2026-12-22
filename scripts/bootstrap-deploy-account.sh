#!/usr/bin/env bash
# One-shot: install Docker (setup-vps) + finalize deploy user for /opt/apps and docker group.
# Run as root on a fresh VPS:
#   curl -fsSL ... | bash
#   or: sudo bash bootstrap-deploy-account.sh
set -euo pipefail

if [[ "${EUID:-}" -ne 0 ]]; then
  echo "Run as root: sudo bash $0"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY_USER="${DEPLOY_USER:-deploy}"
DEPLOY_PUBKEY_FILE="${DEPLOY_PUBKEY_FILE:-/home/$DEPLOY_USER/.ssh/authorized_keys}"

bash "$SCRIPT_DIR/setup-vps.sh"
bash "$SCRIPT_DIR/setup-deploy-user.sh"

# Ensure existing deploy keeps SSH keys; do not overwrite authorized_keys
if [[ -f "$DEPLOY_PUBKEY_FILE" ]]; then
  echo "SSH keys for $DEPLOY_USER: $DEPLOY_PUBKEY_FILE"
fi

usermod -aG docker "$DEPLOY_USER" 2>/dev/null || true
mkdir -p /opt/apps
chown -R "$DEPLOY_USER:$DEPLOY_USER" /opt/apps

echo ""
echo "=== Bootstrap complete ==="
echo "Log in as: ssh deploy@$(hostname -I | awk '{print $1}')"
echo "Verify:    docker run --rm hello-world"