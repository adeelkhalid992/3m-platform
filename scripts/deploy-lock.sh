#!/usr/bin/env bash
set -euo pipefail

LOCKFILE="/opt/apps/.deploy-lock"

lock() {
  echo "$(date -Is) - ${1:-manual lock}" | sudo tee "$LOCKFILE" >/dev/null
  echo "Deployments locked."
}

unlock() {
  sudo rm -f "$LOCKFILE"
  echo "Deployments unlocked."
}

check() {
  if [[ -f "$LOCKFILE" ]]; then
    echo "Deployments locked: $(cat "$LOCKFILE")"
    exit 1
  fi
}

cmd="${1:-check}"
case "$cmd" in
  lock) lock "${2:-}" ;;
  unlock) unlock ;;
  check) check ;;
  *) echo "Usage: $0 {lock|unlock|check} [reason]"; exit 1 ;;
esac