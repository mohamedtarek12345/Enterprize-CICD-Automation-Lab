#!/usr/bin/env bash
# Minimal smoke test for sample-app
set -euo pipefail

PORT=${PORT:-3000}
HEALTH_URL="http://127.0.0.1:${PORT}/healthz"
READY_URL="http://127.0.0.1:${PORT}/ready"

curl -fsS --retry 3 "$HEALTH_URL" || { echo "health check failed"; exit 2; }
curl -fsS --retry 3 "$READY_URL" || { echo "ready check failed"; exit 3; }
echo "OK"
