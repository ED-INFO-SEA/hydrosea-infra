#!/bin/sh
set -eu
services='postgres postgres-exporter keycloak minio minio-init rabbitmq rabbitmq-init docker-proxy traefik prometheus grafana'
reseaux='base_donnees identite messagerie stockage supervision frontal docker_proxy'
docker compose --env-file .env.example -f compose.yaml -f docker/compose/local.yaml config --quiet
if grep -RInE 'image:[[:space:]]*[^#[:space:]]+:latest([[:space:]]|$)' --include='*.yaml' --include='*.yml' .; then echo 'Tag latest interdit.' >&2; exit 1; fi
for service in $services; do grep -qE "^  $service:" compose.yaml || { echo "Service absent: $service" >&2; exit 1; }; done
for service in postgres keycloak minio rabbitmq docker-proxy traefik prometheus grafana; do
  awk "/^  $service:/{dans=1;next} /^  [a-z]/{dans=0} dans && /healthcheck:/{trouve=1} END{exit !trouve}" compose.yaml || { echo "Contrôle de santé absent: $service" >&2; exit 1; }
done
for reseau in $reseaux; do grep -qE "^  $reseau:" compose.yaml || { echo "Réseau absent: $reseau" >&2; exit 1; }; done
for reseau in base_donnees identite messagerie stockage supervision docker_proxy; do grep -q "^  $reseau: {internal: true}" compose.yaml || { echo "Réseau non interne: $reseau" >&2; exit 1; }; done
grep -q 'networks: \[base_donnees, supervision\]' compose.yaml
grep -q 'networks: \[frontal, identite, base_donnees\]' compose.yaml
grep -q 'networks: \[frontal, stockage\]' compose.yaml
grep -q 'networks: \[messagerie, supervision\]' compose.yaml
grep -q 'networks: \[frontal, supervision, docker_proxy\]' compose.yaml
grep -q 'image: tecnativa/docker-socket-proxy:v0.4.2' compose.yaml
grep -q 'image: traefik:v3.6.16' compose.yaml
grep -q 'DOCKER_API_VERSION: "1.44"' compose.yaml
for api in CONTAINERS NETWORKS SERVICES INFO EVENTS VERSION PING; do grep -q "      $api: '1'" compose.yaml || { echo "API Docker absente du proxy: $api" >&2; exit 1; }; done
for api in POST SECRETS VOLUMES EXEC SYSTEM; do grep -q "      $api: '0'" compose.yaml || { echo "API Docker non explicitement refusée: $api" >&2; exit 1; }; done
grep -q 'endpoint: tcp://docker-proxy:2375' docker/traefik/traefik.yaml
test "$(grep -c '/var/run/docker.sock:/var/run/docker.sock:ro' compose.yaml)" -eq 1
if awk '/^  traefik:/{dans=1;next} /^  [a-z]/{dans=0} dans{print}' compose.yaml | grep -q docker.sock; then echo 'Socket Docker monté dans Traefik.' >&2; exit 1; fi
if grep -qE 'KC_DB_(USERNAME|PASSWORD):.*POSTGRES_ADMIN|DATA_SOURCE_NAME:.*POSTGRES_ADMIN' compose.yaml; then echo 'Compte administrateur PostgreSQL réutilisé.' >&2; exit 1; fi
grep -q 'KEYCLOAK_DB_USER' docker/postgres/init/001-roles-et-extensions.sh
grep -q 'POSTGRES_SUPERVISION_USER' docker/postgres/init/001-roles-et-extensions.sh
grep -q 'GRANT pg_monitor' docker/postgres/init/001-roles-et-extensions.sh
grep -q 'GRANT CREATE ON DATABASE.*hydrosea_migration' docker/postgres/init/001-roles-et-extensions.sh
grep -q 'REVOKE CREATE ON DATABASE.*hydrosea_app' docker/postgres/init/001-roles-et-extensions.sh
grep -q "vhost='%2F'" docker/rabbitmq/initialiser.sh
# Recherche volontaire du texte littéral `$vhost` dans le script cible.
# shellcheck disable=SC2016
grep -q 'permissions/\$vhost/hydrosea_app' docker/rabbitmq/initialiser.sh
grep -q 'local/hydrosea-documents' docker/minio/initialiser.sh
if grep -RIn 'documents-metier' docker compose.yaml .env.example; then echo 'Ancien nom de bucket encore actif.' >&2; exit 1; fi
grep -q 'arn:aws:s3:::hydrosea-documents' docker/minio/initialiser.sh
if grep -q 'policy attach local readwrite' docker/minio/initialiser.sh; then echo 'Politique MinIO globale interdite.' >&2; exit 1; fi
grep -q "\^\[a-z\]\[a-z0-9_\].*0,62" scripts/valider-nom-base.sh
grep -q 'verifier-somme-sauvegarde.sh' scripts/restaurer-postgresql.sh
grep -q 'sha256sum -c' scripts/verifier-somme-sauvegarde.sh
# shellcheck disable=SC2016
grep -q -- '-- "$base"' scripts/restaurer-postgresql.sh
if grep -E '^ *- uses:' .github/workflows/validation-infrastructure.yml | grep -Ev '@[0-9a-f]{40}( |$)'; then echo 'Action GitHub non épinglée par SHA.' >&2; exit 1; fi
if grep -q 'feature/socle-infrastructure' .github/workflows/validation-infrastructure.yml; then echo 'Push de branche de fonctionnalité encore déclaré.' >&2; exit 1; fi
grep -q 'HYDROSEA_ENV.*production' scripts/commun.sh
if HYDROSEA_ENV=production sh scripts/demarrer.sh >/dev/null 2>&1; then echo 'Production non refusée.' >&2; exit 1; fi
awk '/image:/{print $2}' compose.yaml | while read -r image; do
  grep -Fq "\`$image\`" documentation/Provenance-images.md || { echo "Image non documentée: $image" >&2; exit 1; }
done
if grep -E '(^|[^0-9])(5432|5672|9000|9090|3000):' compose.yaml; then echo 'Port sensible publié.' >&2; exit 1; fi
grep -q "127.0.0.1:9001:9001" docker/compose/local.yaml
grep -q "127.0.0.1:15672:15672" docker/compose/local.yaml
if grep -RInE '(password|secret)[[:space:]]*[:=][[:space:]]*[A-Za-z0-9+/]{20,}' --exclude='.env.example' --exclude='controle-statique.sh' .; then
  echo 'Secret probable détecté.' >&2
  exit 1
fi
echo 'Contrôles statiques conformes.'
