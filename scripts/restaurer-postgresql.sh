#!/bin/sh
set -eu
repertoire=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
fichier=${1:?Usage: restaurer-postgresql.sh sauvegarde.dump base_cible [--confirmer-ecrasement] [--accepter-sans-somme]}
base=${2:?La base cible est obligatoire.}
shift 2
confirmation=non
option_somme=''
for option in "$@"; do
  case "$option" in
    --confirmer-ecrasement) confirmation=oui ;;
    --accepter-sans-somme) option_somme=$option ;;
    *) echo "Option inconnue : $option" >&2; exit 2 ;;
  esac
done
sh "$repertoire/valider-nom-base.sh" "$base"
[ -f "$fichier" ] || { echo 'Sauvegarde absente.' >&2; exit 2; }
sh "$repertoire/verifier-somme-sauvegarde.sh" "$fichier" "$option_somme"
# shellcheck source=commun.sh
. "$repertoire/commun.sh"
if printf "SELECT 1 FROM pg_database WHERE datname = :'nom_base';\n" | compose exec -T postgres psql -U "$POSTGRES_ADMIN" --set=nom_base="$base" -Atq | grep -q 1; then
  [ "$confirmation" = oui ] || { echo 'Base existante : confirmation explicite requise.' >&2; exit 3; }
  compose exec -T postgres dropdb -U "$POSTGRES_ADMIN" --force -- "$base"
fi
compose exec -T postgres createdb -U "$POSTGRES_ADMIN" -- "$base"
compose exec -T -e PGPASSWORD="$POSTGRES_ADMIN_PASSWORD" postgres pg_restore -U "$POSTGRES_ADMIN" --dbname="$base" --no-owner < "$fichier"
