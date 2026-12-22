#!/usr/bin/env bash
# Create a non-root deploy user for Docker, git, and GitHub Actions runner.
# Run as root after setup-vps.sh:
#   sudo DEPLOY_USER=deploy DEPLOY_PUBKEY_FILE=/root/deploy.pub bash scripts/setup-deploy-user.sh
set -euo pipefail

if [[ "${EUID:-}" -ne 0 ]]; then
  echo "Run as root: sudo bash scripts/setup-deploy-user.sh"
  exit 1
fi

DEPLOY_USER="${DEPLOY_USER:-deploy}"
DEPLOY_PUBKEY_FILE="${DEPLOY_PUBKEY_FILE:-}"
DEPLOY_PUBKEY="${DEPLOY_PUBKEY:-}"

if id "$DEPLOY_USER" &>/dev/null; then
  echo "User $DEPLOY_USER already exists"
else
  useradd -m -s /bin/bash "$DEPLOY_USER"
  echo "Created user $DEPLOY_USER"
fi

usermod -aG docker "$DEPLOY_USER"

mkdir -p /opt/apps
chown -R "$DEPLOY_USER:$DEPLOY_USER" /opt/apps

install -d -m 700 -o "$DEPLOY_USER" -g "$DEPLOY_USER" "/home/$DEPLOY_USER/.ssh"
auth_keys="/home/$DEPLOY_USER/.ssh/authorized_keys"
touch "$auth_keys"
chown "$DEPLOY_USER:$DEPLOY_USER" "$auth_keys"
chmod 600 "$auth_keys"

if [[ -n "$DEPLOY_PUBKEY_FILE" && -f "$DEPLOY_PUBKEY_FILE" ]]; then
  if ! grep -qF "$(cat "$DEPLOY_PUBKEY_FILE")" "$auth_keys" 2>/dev/null; then
    cat "$DEPLOY_PUBKEY_FILE" >>"$auth_keys"
    echo "Installed public key from $DEPLOY_PUBKEY_FILE"
  fi
elif [[ -n "$DEPLOY_PUBKEY" ]]; then
  if ! grep -qF "$DEPLOY_PUBKEY" "$auth_keys" 2>/dev/null; then
    echo "$DEPLOY_PUBKEY" >>"$auth_keys"
    echo "Installed public key from DEPLOY_PUBKEY"
  fi
else
  echo "No DEPLOY_PUBKEY_FILE or DEPLOY_PUBKEY — add your SSH key to $auth_keys before disabling root login."
fi

# Passwordless sudo only for docker (optional — runner uses docker group)
if [[ ! -f "/etc/sudoers.d/$DEPLOY_USER-docker" ]]; then
  echo "$DEPLOY_USER ALL=(ALL) NOPASSWD: /usr/bin/docker, /usr/bin/docker compose" >/etc/sudoers.d/"$DEPLOY_USER-docker"
  chmod 440 "/etc/sudoers.d/$DEPLOY_USER-docker"
fi

echo ""
echo "Deploy user ready: $DEPLOY_USER (docker group, owns /opt/apps)"
echo "Next: ssh ${DEPLOY_USER}@<host> and clone repos under /opt/apps"