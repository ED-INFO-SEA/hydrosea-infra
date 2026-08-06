#!/bin/sh
set -eu
services='postgres postgres-exporter keycloak minio minio-init rabbitmq rabbitmq-init traefik prometheus grafana'
docker compose --env-file .env.example -f compose.yaml -f docker/compose/local.yaml config --quiet
if grep -RInE 'image:[[:space:]]*[^#[:space:]]+:latest([[:space:]]|$)' --include='*.yaml' --include='*.yml' .; then echo 'Tag latest interdit.' >&2; exit 1; fi
for service in $services; do grep -qE "^  $service:" compose.yaml || { echo "Service absent: $service" >&2; exit 1; }; done
for service in postgres keycloak minio rabbitmq traefik prometheus grafana; do
  awk "/^  $service:/{dans=1;next} /^  [a-z]/{dans=0} dans && /healthcheck:/{trouve=1} END{exit !trouve}" compose.yaml || { echo "Contrôle de santé absent: $service" >&2; exit 1; }
done
grep -q 'donnees: {internal: true}' compose.yaml
grep -q 'supervision: {internal: true}' compose.yaml
if grep -RInE '(password|secret)[[:space:]]*[:=][[:space:]]*[A-Za-z0-9+/]{20,}' --exclude='.env.example' --exclude='controle-statique.sh' .; then
  echo 'Secret probable détecté.' >&2
  exit 1
fi
echo 'Contrôles statiques conformes.'
