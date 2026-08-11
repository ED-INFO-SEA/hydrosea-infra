#!/bin/sh
set -eu
# shellcheck source=commun.sh
. "$(dirname "$0")/commun.sh"
compose ps --status running
compose exec -T postgres psql -U "$POSTGRES_ADMIN" -d "$POSTGRES_DB" -Atqc "SELECT extname FROM pg_extension WHERE extname IN ('postgis','pgcrypto','btree_gist')" | grep -q postgis
compose exec -T -e PGPASSWORD="$KEYCLOAK_DB_PASSWORD" postgres psql -U "$KEYCLOAK_DB_USER" -d "$KEYCLOAK_DB" -Atqc 'SELECT current_user' | grep -qx "$KEYCLOAK_DB_USER"
if compose exec -T -e PGPASSWORD="$KEYCLOAK_DB_PASSWORD" postgres psql -U "$KEYCLOAK_DB_USER" -d "$POSTGRES_DB" -Atqc 'SELECT 1' >/dev/null 2>&1; then echo 'Keycloak accède à la base métier.' >&2; exit 1; fi
compose exec -T -e PGPASSWORD="$POSTGRES_SUPERVISION_PASSWORD" postgres psql -U "$POSTGRES_SUPERVISION_USER" -d "$POSTGRES_DB" -Atqc 'SELECT current_user' | grep -qx "$POSTGRES_SUPERVISION_USER"
if compose exec -T -e PGPASSWORD="$POSTGRES_SUPERVISION_PASSWORD" postgres psql -U "$POSTGRES_SUPERVISION_USER" -d "$POSTGRES_DB" -c 'CREATE TABLE public.interdit_supervision(id integer)' >/dev/null 2>&1; then echo "Le rôle de supervision possède un droit d’écriture." >&2; exit 1; fi
compose exec -T -e PGPASSWORD="$POSTGRES_MIGRATION_PASSWORD" postgres psql -U hydrosea_migration -d "$POSTGRES_DB" -Atqc "SELECT has_database_privilege(current_user, current_database(), 'CONNECT') AND has_database_privilege(current_user, current_database(), 'CREATE')" | grep -qx t
compose exec -T -e PGPASSWORD="$POSTGRES_APP_PASSWORD" postgres psql -U hydrosea_app -d "$POSTGRES_DB" -Atqc "SELECT has_database_privilege(current_user, current_database(), 'CONNECT') AND NOT has_database_privilege(current_user, current_database(), 'CREATE')" | grep -qx t
compose exec -T keycloak sh -c "exec 3<>/dev/tcp/127.0.0.1/9000; echo -e 'GET /health/ready HTTP/1.0\r\n\r\n' >&3; grep -q '200 OK' <&3"
compose exec -T minio mc ready local
compose exec -T rabbitmq rabbitmq-diagnostics -q check_running
compose run --rm rabbitmq-init
compose run --rm rabbitmq-init
compose exec -T rabbitmq rabbitmqctl authenticate_user hydrosea_app "$RABBITMQ_APP_PASSWORD"
compose exec -T rabbitmq rabbitmqctl list_user_permissions hydrosea_app | awk '$1 == "/" && $2 == "^hydrosea\\." && $3 == "^hydrosea\\." && $4 == "^hydrosea\\." {trouve=1} END {exit !trouve}'
compose run --rm minio-init
compose run --rm minio-init
# Les variables sont développées dans le conteneur ponctuel, pas par ce shell.
# shellcheck disable=SC2016
compose run --rm --entrypoint sh minio-init -c 'mc alias set verification http://minio:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null && mc stat verification/hydrosea-documents >/dev/null && mc admin policy entities verification --policy hydrosea-app' | grep -q "$MINIO_APP_USER"
compose exec -T prometheus promtool check config /etc/prometheus/prometheus.yaml
compose exec -T grafana wget -q --spider http://localhost:3000/api/health
compose exec -T traefik traefik healthcheck --ping
compose exec -T grafana wget -q --spider --header='Host: auth.hydrosea.local' http://traefik/realms/hydrosea/.well-known/openid-configuration
compose exec -T grafana wget -q --spider --header='Host: stockage.hydrosea.local' http://traefik/minio/health/live
compose exec -T grafana wget -q --spider --header='Host: grafana.hydrosea.local' http://traefik/api/health
compose exec -T traefik wget -qO- http://docker-proxy:2375/_ping | grep -q OK
compose exec -T traefik wget -qO- http://docker-proxy:2375/version | grep -q 'ApiVersion'
compose exec -T traefik wget -qO- http://docker-proxy:2375/containers/json | grep -q '\['
# shellcheck disable=SC2016
test "$(compose ps -q traefik | xargs docker inspect --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}')" = 'hydrosea_docker_proxy hydrosea_frontal hydrosea_supervision '
# shellcheck disable=SC2016
test "$(compose ps -q minio | xargs docker inspect --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}')" = 'hydrosea_frontal hydrosea_stockage '
# shellcheck disable=SC2016
test "$(compose ps -q rabbitmq | xargs docker inspect --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}')" = 'hydrosea_messagerie hydrosea_supervision '
