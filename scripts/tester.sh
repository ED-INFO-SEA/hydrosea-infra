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
compose exec -T keycloak sh -c "exec 3<>/dev/tcp/127.0.0.1/9000; echo -e 'GET /health/ready HTTP/1.0\r\n\r\n' >&3; grep -q '200 OK' <&3"
compose exec -T minio mc ready local
compose exec -T rabbitmq rabbitmq-diagnostics -q check_running
compose exec -T prometheus promtool check config /etc/prometheus/prometheus.yaml
compose exec -T grafana wget -q --spider http://localhost:3000/api/health
compose exec -T traefik traefik healthcheck --ping
compose exec -T grafana wget -q --spider --header='Host: auth.hydrosea.local' http://traefik/realms/hydrosea/.well-known/openid-configuration
# shellcheck disable=SC2016
test "$(compose ps -q traefik | xargs docker inspect --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}')" = 'hydrosea_docker_proxy hydrosea_frontal hydrosea_supervision '
# shellcheck disable=SC2016
test "$(compose ps -q minio | xargs docker inspect --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}')" = 'hydrosea_frontal hydrosea_stockage '
# shellcheck disable=SC2016
test "$(compose ps -q rabbitmq | xargs docker inspect --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}')" = 'hydrosea_messagerie hydrosea_supervision '
