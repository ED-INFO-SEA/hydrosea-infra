#!/bin/sh
set -eu
# shellcheck source=commun.sh
. "$(dirname "$0")/commun.sh"
fichier=${1:?Usage: restaurer-postgresql.sh sauvegarde.dump base_cible --confirmer-ecrasement}
base=${2:?La base cible est obligatoire.}
[ -f "$fichier" ] || { echo 'Sauvegarde absente.' >&2; exit 2; }
if compose exec -T postgres psql -U "$POSTGRES_ADMIN" -Atqc "SELECT 1 FROM pg_database WHERE datname='$base'" | grep -q 1; then
  [ "${3:-}" = '--confirmer-ecrasement' ] || { echo 'Base existante : confirmation explicite requise.' >&2; exit 3; }
  compose exec -T postgres dropdb -U "$POSTGRES_ADMIN" --force "$base"
fi
compose exec -T postgres createdb -U "$POSTGRES_ADMIN" "$base"
compose exec -T -e PGPASSWORD="$POSTGRES_ADMIN_PASSWORD" postgres pg_restore -U "$POSTGRES_ADMIN" -d "$base" --no-owner < "$fichier"

