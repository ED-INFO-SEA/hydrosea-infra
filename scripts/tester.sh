#!/bin/sh
set -eu
# shellcheck source=commun.sh
. "$(dirname "$0")/commun.sh"
compose ps --status running
compose exec -T postgres psql -U "$POSTGRES_ADMIN" -d "$POSTGRES_DB" -Atqc "SELECT extname FROM pg_extension WHERE extname IN ('postgis','pgcrypto','btree_gist')" | grep -q postgis
compose exec -T keycloak sh -c "exec 3<>/dev/tcp/127.0.0.1/9000; echo -e 'GET /health/ready HTTP/1.0\r\n\r\n' >&3; grep -q '200 OK' <&3"
compose exec -T minio mc ready local
compose exec -T rabbitmq rabbitmq-diagnostics -q check_running
compose exec -T prometheus promtool check config /etc/prometheus/prometheus.yaml
compose exec -T grafana wget -q --spider http://localhost:3000/api/health
compose exec -T traefik traefik healthcheck --ping

