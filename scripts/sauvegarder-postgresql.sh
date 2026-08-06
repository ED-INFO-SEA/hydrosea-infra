#!/bin/sh
set -eu
# shellcheck source=commun.sh
. "$(dirname "$0")/commun.sh"
mkdir -p sauvegardes
horodatage=$(date -u +%Y%m%dT%H%M%SZ)
fichier="sauvegardes/${POSTGRES_DB}_${horodatage}.dump"
journal="${fichier%.dump}.journal"
compose exec -T -e PGPASSWORD="$POSTGRES_ADMIN_PASSWORD" postgres pg_dump -U "$POSTGRES_ADMIN" -d "$POSTGRES_DB" -Fc > "$fichier"
(cd "$(dirname "$fichier")" && sha256sum "$(basename "$fichier")") > "$fichier.sha256"
printf '%s sauvegarde=%s base=%s\n' "$(date -u +%FT%TZ)" "$fichier" "$POSTGRES_DB" > "$journal"
find sauvegardes -type f -mtime "+${RETENTION_SAUVEGARDES_JOURS:-14}" \( -name '*.dump' -o -name '*.sha256' -o -name '*.journal' \) -delete
echo "$fichier"
