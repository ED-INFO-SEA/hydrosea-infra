#!/bin/sh
set -eu
if [ "${HYDROSEA_ENV:-local}" = production ]; then
  echo "Démarrage refusé : les secrets par variables d’environnement et Keycloak start-dev sont interdits en production." >&2
  exit 10
fi
racine=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$racine"
if [ ! -f .env ]; then
  echo "Le fichier .env est absent. Copier .env.example et remplacer tous les marqueurs CHANGER_LOCAL_." >&2
  exit 2
fi
set -a
# shellcheck disable=SC1091
. ./.env
set +a
compose() {
  if [ "${HYDROSEA_ENV:-local}" = integration ]; then
    docker compose --env-file .env -f compose.yaml "$@"
  else
    docker compose --env-file .env -f compose.yaml -f docker/compose/local.yaml "$@"
  fi
}
