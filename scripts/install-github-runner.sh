#!/usr/bin/env bash
set -euo pipefail

# Usage (org-level runner example):
#   export RUNNER_URL="https://github.com/YOUR_ORG"
#   export RUNNER_TOKEN="<registration-token-from-github>"
#   export RUNNER_NAME="contabo-erp-staging"
#   bash install-github-runner.sh
#
# Override runner package version (must be >= GitHub minimum; see repo Settings → Actions → Runners → New):
#   export RUNNER_VERSION="2.339.0"

: "${RUNNER_URL:?Set RUNNER_URL}"
: "${RUNNER_TOKEN:?Set RUNNER_TOKEN (short-lived registration token)}"
: "${RUNNER_NAME:=contabo-erp-staging}"

RUNNER_USER="${RUNNER_USER:-$USER}"
RUNNER_DIR="/opt/actions-runner"
RUNNER_VERSION="${RUNNER_VERSION:-2.339.0}"

sudo mkdir -p "$RUNNER_DIR"
sudo chown "$RUNNER_USER:$RUNNER_USER" "$RUNNER_DIR"
cd "$RUNNER_DIR"

if [[ -f ./svc.sh ]]; then
  sudo ./svc.sh stop 2>/dev/null || true
  sudo ./svc.sh uninstall 2>/dev/null || true
fi

if [[ -f ./config.sh ]]; then
  echo "Removing previous runner files (upgrade to ${RUNNER_VERSION})..."
  rm -rf ./*
fi

curl -fsSL -o actions-runner.tar.gz \
  "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz"
tar xzf actions-runner.tar.gz
rm actions-runner.tar.gz

./config.sh --url "$RUNNER_URL" --token "$RUNNER_TOKEN" --name "$RUNNER_NAME" \
  --labels self-hosted,linux,staging --unattended --replace

sudo ./svc.sh install "$RUNNER_USER"
sudo ./svc.sh start

echo "GitHub Actions runner ${RUNNER_VERSION} installed. Workflows: runs-on: [self-hosted, linux, staging]"