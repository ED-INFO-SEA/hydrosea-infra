#!/bin/sh
set -eu
if [ "${HYDROSEA_ENV:-local}" = production ]; then
  echo 'Initialisation refusée : les secrets par variables d’environnement et Keycloak start-dev sont interdits en production.' >&2
  exit 10
fi
command -v docker >/dev/null || { echo 'Docker est requis.' >&2; exit 2; }
docker compose version >/dev/null
racine=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$racine"
[ -f .env ] || cp .env.example .env
if grep -q 'CHANGER_LOCAL_' .env; then
  echo 'Remplacer les marqueurs CHANGER_LOCAL_ dans .env avant le démarrage.' >&2
  exit 2
fi
# shellcheck source=commun.sh
. ./scripts/commun.sh
compose config --quiet
"$racine/scripts/demarrer.sh"
compose exec -T postgres psql -U "$POSTGRES_ADMIN" -d "$POSTGRES_DB" -c 'SELECT PostGIS_Version();' >/dev/null
printf '%s\n' 'HydroSEA est prêt :' '  http://auth.hydrosea.local' '  http://stockage.hydrosea.local' '  http://grafana.hydrosea.local'
