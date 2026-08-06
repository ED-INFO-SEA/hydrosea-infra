#!/bin/sh
set -eu
base=http://rabbitmq:15672/api
auth="$RABBITMQ_ADMIN:$RABBITMQ_ADMIN_PASSWORD"
json='content-type: application/json'
curl --fail --silent --show-error -u "$auth" -H "$json" -X PUT "$base/vhosts/hydrosea"
curl --fail --silent --show-error -u "$auth" -H 'content-type: application/json' -X PUT "$base/users/hydrosea_app" --data "{\"password\":\"$RABBITMQ_APP_PASSWORD\",\"tags\":\"\"}"
curl --fail --silent --show-error -u "$auth" -H 'content-type: application/json' -X PUT "$base/permissions/hydrosea/hydrosea_app" --data '{"configure":"^$","write":"^hydrosea\\.metier$","read":"^hydrosea\\.evenements\\.(publication|erreurs)$"}'
curl --fail --silent --show-error -u "$auth" -H "$json" -X PUT "$base/exchanges/hydrosea/hydrosea.metier" --data '{"type":"topic","durable":true,"auto_delete":false,"internal":false,"arguments":{}}'
curl --fail --silent --show-error -u "$auth" -H "$json" -X PUT "$base/queues/hydrosea/hydrosea.evenements.publication" --data '{"durable":true,"auto_delete":false,"arguments":{"x-dead-letter-exchange":"hydrosea.metier","x-dead-letter-routing-key":"erreur"}}'
curl --fail --silent --show-error -u "$auth" -H "$json" -X PUT "$base/queues/hydrosea/hydrosea.evenements.erreurs" --data '{"durable":true,"auto_delete":false,"arguments":{}}'
curl --fail --silent --show-error -u "$auth" -H "$json" -X POST "$base/bindings/hydrosea/e/hydrosea.metier/q/hydrosea.evenements.publication" --data '{"routing_key":"evenement.#","arguments":{}}'
curl --fail --silent --show-error -u "$auth" -H "$json" -X POST "$base/bindings/hydrosea/e/hydrosea.metier/q/hydrosea.evenements.erreurs" --data '{"routing_key":"erreur","arguments":{}}'
curl --fail --silent --show-error -u "$auth" -H "$json" -X PUT "$base/policies/hydrosea/reprise-evenements" --data '{"pattern":"^hydrosea\\.evenements\\.","apply-to":"queues","definition":{"delivery-limit":5},"priority":0}'
