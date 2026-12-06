#!/usr/bin/env bash
set -euo pipefail

# Usage: rollback.sh <app-dir> <previous-image-tag>
# Example: /opt/apps/infrastructure/scripts/rollback.sh /opt/apps/martflow abc1234

APP_DIR="${1:?app directory}"
PREVIOUS_TAG="${2:?previous image tag}"

cd "$APP_DIR"
export IMAGE_TAG="$PREVIOUS_TAG"
docker compose -f deploy/docker-compose.prod.yml pull || true
docker compose -f deploy/docker-compose.prod.yml up -d --remove-orphans

if [[ -n "${SLACK_WEBHOOK_URL:-}" ]]; then
  curl -sS -X POST "$SLACK_WEBHOOK_URL" \
    -H 'Content-type: application/json' \
    -d "{\"text\":\"Rollback: $(basename \"$APP_DIR\") deployed image tag ${PREVIOUS_TAG}\"}" || true
fi