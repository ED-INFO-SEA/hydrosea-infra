#!/bin/sh
set -eu
# shellcheck source=../scripts/commun.sh
. "$(dirname "$0")/../scripts/commun.sh"
temp=$(mktemp)
trap 'rm -f "$temp"' EXIT
compose logs --no-color > "$temp"
for secret in "$POSTGRES_ADMIN_PASSWORD" "$POSTGRES_APP_PASSWORD" "$POSTGRES_LECTURE_PASSWORD" "$POSTGRES_MIGRATION_PASSWORD" "$POSTGRES_SUPERVISION_PASSWORD" "$KEYCLOAK_DB_PASSWORD" "$KEYCLOAK_ADMIN_PASSWORD" "$KEYCLOAK_API_SECRET" "$KEYCLOAK_ADMIN_TECHNIQUE_SECRET" "$MINIO_ROOT_PASSWORD" "$MINIO_APP_PASSWORD" "$RABBITMQ_ADMIN_PASSWORD" "$RABBITMQ_APP_PASSWORD" "$GRAFANA_ADMIN_PASSWORD"; do
  if grep -Fq -- "$secret" "$temp"; then echo 'Un secret complet est présent dans les journaux.' >&2; exit 1; fi
done
