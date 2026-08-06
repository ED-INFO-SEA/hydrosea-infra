SHELL := /bin/sh
.PHONY: verifier demarrer arreter redemarrer etat journaux initialiser tester sauvegarder restaurer nettoyer
verifier:
	docker compose --env-file .env.example -f compose.yaml -f docker/compose/local.yaml config --quiet
	sh tests/controle-statique.sh
demarrer:
	docker compose --env-file .env -f compose.yaml -f docker/compose/local.yaml up -d --wait
arreter:
	docker compose --env-file .env -f compose.yaml -f docker/compose/local.yaml down
redemarrer: arreter demarrer
etat:
	docker compose --env-file .env -f compose.yaml -f docker/compose/local.yaml ps
journaux:
	docker compose --env-file .env -f compose.yaml -f docker/compose/local.yaml logs --tail=200 -f
initialiser:
	sh scripts/initialiser.sh
tester:
	sh scripts/tester.sh
sauvegarder:
	sh scripts/sauvegarder-postgresql.sh
restaurer:
	@test -n "$(SAUVEGARDE)" -a -n "$(BASE)" || (echo 'SAUVEGARDE et BASE obligatoires'; exit 2)
	sh scripts/restaurer-postgresql.sh "$(SAUVEGARDE)" "$(BASE)"
nettoyer:
	@printf 'Supprimer également les volumes persistants ? Taper SUPPRIMER : '; read reponse; \
	if [ "$$reponse" = SUPPRIMER ]; then docker compose --env-file .env -f compose.yaml -f docker/compose/local.yaml down --volumes --remove-orphans; else docker compose --env-file .env -f compose.yaml -f docker/compose/local.yaml down --remove-orphans; fi

