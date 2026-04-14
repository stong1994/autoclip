#!/bin/bash

set -euo pipefail

export PYTHONPATH=/app
export PYTHONUNBUFFERED=1

PORT="${PORT:-8000}"
CELERY_CONCURRENCY="${CELERY_CONCURRENCY:-2}"

mkdir -p /app/data/projects /app/data/uploads /app/data/temp /app/data/output /app/logs

celery -A backend.core.celery_app worker --loglevel=info --concurrency="${CELERY_CONCURRENCY}" &
CELERY_PID=$!

cleanup() {
  if kill -0 "${CELERY_PID}" 2>/dev/null; then
    kill "${CELERY_PID}" 2>/dev/null || true
    wait "${CELERY_PID}" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

python -m uvicorn backend.main:app --host 0.0.0.0 --port "${PORT}"
