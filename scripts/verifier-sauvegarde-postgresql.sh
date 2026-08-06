#!/bin/sh
set -eu
# shellcheck source=commun.sh
. "$(dirname "$0")/commun.sh"
fichier=${1:?Usage: verifier-sauvegarde-postgresql.sh sauvegarde.dump}
sha256sum -c "$fichier.sha256"
base="hydrosea_verification_$(date +%s)"
sh "$racine/scripts/restaurer-postgresql.sh" "$fichier" "$base"
compose exec -T postgres psql -U "$POSTGRES_ADMIN" -d "$base" -c 'SELECT PostGIS_Version();' >/dev/null
compose exec -T postgres dropdb -U "$POSTGRES_ADMIN" --force -- "$base"
