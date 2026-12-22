#!/usr/bin/env bash
set -euo pipefail

# Usage (org-level runner example):
#   export RUNNER_URL="https://github.com/YOUR_ORG"
#   export RUNNER_TOKEN="<registration-token-from-github>"
#   export RUNNER_NAME="contabo-erp-staging"
#   bash install-github-runner.sh

: "${RUNNER_URL:?Set RUNNER_URL}"
: "${RUNNER_TOKEN:?Set RUNNER_TOKEN (short-lived registration token)}"
: "${RUNNER_NAME:=contabo-erp-staging}"
RUNNER_LABELS="${RUNNER_LABELS:-self-hosted,linux,staging}"

RUNNER_USER="${RUNNER_USER:-$USER}"
RUNNER_DIR="/opt/actions-runner"

sudo mkdir -p "$RUNNER_DIR"
sudo chown "$RUNNER_USER:$RUNNER_USER" "$RUNNER_DIR"
cd "$RUNNER_DIR"

if [[ ! -f ./config.sh ]]; then
  RUNNER_VERSION="2.322.0"
  curl -fsSL -o actions-runner.tar.gz \
    "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz"
  tar xzf actions-runner.tar.gz
  rm actions-runner.tar.gz
fi

./config.sh --url "$RUNNER_URL" --token "$RUNNER_TOKEN" --name "$RUNNER_NAME" --labels "$RUNNER_LABELS" --unattended --replace

sudo ./svc.sh install "$RUNNER_USER"
sudo ./svc.sh start

echo "GitHub Actions runner installed. Add runs-on: [self-hosted, staging] in workflows."