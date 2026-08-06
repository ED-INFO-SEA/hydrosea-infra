#!/bin/sh
set -eu
# shellcheck source=commun.sh
. "$(dirname "$0")/commun.sh"
services='postgres postgres-exporter keycloak minio rabbitmq docker-proxy traefik prometheus grafana'
# shellcheck disable=SC2086
compose up -d --wait $services
compose run --rm --no-deps minio-init
compose run --rm --no-deps rabbitmq-init
