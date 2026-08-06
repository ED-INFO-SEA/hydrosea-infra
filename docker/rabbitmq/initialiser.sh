#!/bin/sh
set -eu
base=http://rabbitmq:15672/api
auth="$RABBITMQ_ADMIN:$RABBITMQ_ADMIN_PASSWORD"
curl --fail --silent --show-error -u "$auth" -H 'content-type: application/json' -X PUT "$base/users/hydrosea_app" --data "{\"password\":\"$RABBITMQ_APP_PASSWORD\",\"tags\":\"\"}"
curl --fail --silent --show-error -u "$auth" -H 'content-type: application/json' -X PUT "$base/permissions/hydrosea/hydrosea_app" --data '{"configure":"^$","write":"^hydrosea\\.metier$","read":"^hydrosea\\.evenements\\.(publication|erreurs)$"}'

