#!/usr/bin/env bash
set -euo pipefail

if [ -d /run/secrets ]; then
  while IFS= read -r -d '' file; do
    name="$(basename "$file")"
    [ -n "$name" ] || continue
    export "${name}=$(cat "$file")"
  done < <(find /run/secrets -type f -print0)
fi

dsn="host=${NETBIRD_DB_HOST:-postgres} port=${NETBIRD_DB_PORT:-5432} user=${NETBIRD_DB_USER} password=${NETBIRD_DB_PASSWORD} dbname=${NETBIRD_DB_NAME} sslmode=disable"

escape() {
  printf '%s' "$1" | sed -e 's/[\\&|]/\\&/g'
}

sed \
  -e "s|__AUTH_SECRET__|$(escape "${NB_AUTH_SECRET}")|g" \
  -e "s|__STORE_ENCRYPTION_KEY__|$(escape "${NB_STORE_ENCRYPTION_KEY}")|g" \
  -e "s|__POSTGRES_DSN__|$(escape "$dsn")|g" \
  -e "s|__OWNER_USER__|$(escape "${NETBIRD_OWNER_USER:-}")|g" \
  -e "s|__OWNER_PASSWORD__|$(escape "${NETBIRD_OWNER_PASSWORD:-}")|g" \
  /etc/netbird/config.yaml >/tmp/netbird-config.yaml

exec /go/bin/netbird-server --config /tmp/netbird-config.yaml
