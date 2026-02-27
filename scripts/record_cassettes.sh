#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
COMPOSE_FILE="$PROJECT_DIR/docker-compose.test.yml"
NC_URL="http://localhost:8080"

echo "==> Starting Nextcloud container..."
docker compose -f "$COMPOSE_FILE" up -d

echo "==> Waiting for Nextcloud to be ready..."
MAX_WAIT=180
ELAPSED=0
while true; do
  if curl -sf "$NC_URL/status.php" 2>/dev/null | grep -q '"installed":true'; then
    echo "    Nextcloud is ready! (${ELAPSED}s)"
    break
  fi
  if [ "$ELAPSED" -ge "$MAX_WAIT" ]; then
    echo "    ERROR: Nextcloud did not become ready within ${MAX_WAIT}s"
    docker compose -f "$COMPOSE_FILE" logs nextcloud
    docker compose -f "$COMPOSE_FILE" down -v
    exit 1
  fi
  sleep 3
  ELAPSED=$((ELAPSED + 3))
  echo "    Waiting... (${ELAPSED}s)"
done

# Disable password_policy to prevent HIBP lookups blocking test user creation
echo "==> Disabling password_policy app..."
docker compose -f "$COMPOSE_FILE" exec -u www-data nextcloud php occ app:disable password_policy || true

# Enable/install required apps
echo "==> Enabling apps..."
docker compose -f "$COMPOSE_FILE" exec -u www-data nextcloud php occ app:enable activity || true
docker compose -f "$COMPOSE_FILE" exec -u www-data nextcloud php occ app:enable weather_status || true

echo "==> Installing Notes app..."
docker compose -f "$COMPOSE_FILE" exec -u www-data nextcloud php occ app:install notes 2>/dev/null || \
  docker compose -f "$COMPOSE_FILE" exec -u www-data nextcloud php occ app:enable notes 2>/dev/null || \
  echo "    WARNING: Notes app could not be installed (may not be available offline)"

echo "==> Recording cassettes..."
cd "$PROJECT_DIR"
VCR_RECORD_MODE=all bundle exec rake test

echo "==> Tearing down container..."
docker compose -f "$COMPOSE_FILE" down -v

echo "==> Done! Cassettes recorded in test/cassettes/"
