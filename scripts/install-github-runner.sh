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

version_lt() {
  # Usage: version_lt 2.1.0 2.2.0  (returns 0 when first < second)
  local a="${1:?}" b="${2:?}"
  [[ "$(printf '%s\n%s\n' "$a" "$b" | sort -V | head -n 1)" != "$b" ]]
}

MIN_VERSION="2.329.0"
RUNNER_VERSION="${RUNNER_VERSION:-2.338.2}"

current_version=""
if [[ -x ./bin/Runner.Listener ]]; then
  current_version="$(./bin/Runner.Listener --version 2>/dev/null | tr -d '\r' | head -n 1 || true)"
fi

if [[ -z "$current_version" || -z "${current_version// /}" || "$(version_lt "$current_version" "$MIN_VERSION" && echo yes || echo no)" == "yes" ]]; then
  # Existing runner too old (or missing). Replace in-place.
  if [[ -f ./svc.sh ]]; then
    sudo ./svc.sh stop 2>/dev/null || true
    sudo ./svc.sh uninstall 2>/dev/null || true
  fi
  sudo rm -rf "$RUNNER_DIR"/*
  sudo chown "$RUNNER_USER:$RUNNER_USER" "$RUNNER_DIR"
  cd "$RUNNER_DIR"
  curl -fsSL -o actions-runner.tar.gz \
    "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz"
  tar xzf actions-runner.tar.gz
  rm actions-runner.tar.gz
fi

./config.sh --url "$RUNNER_URL" --token "$RUNNER_TOKEN" --name "$RUNNER_NAME" --labels "$RUNNER_LABELS" --unattended --replace

sudo ./svc.sh install "$RUNNER_USER"
sudo ./svc.sh start

echo "GitHub Actions runner installed. Add runs-on: [self-hosted, staging] in workflows."