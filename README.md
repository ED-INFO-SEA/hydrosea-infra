# Socle d’infrastructure HydroSEA

Environnement local et d’intégration reproductible fondé sur Docker Compose. Ce dépôt ne décrit pas une infrastructure de production.

## Démarrage

Prérequis : Docker, Docker Compose, GNU Make et une entrée locale dans le fichier `hosts`.

```sh
cp .env.example .env
# remplacer toutes les valeurs CHANGER_LOCAL_
make initialiser
make tester
```

Services : PostgreSQL/PostGIS 16/3.5, Keycloak 26.2.5, MinIO 2025-04-22, RabbitMQ 4.1.2, Traefik 3.4.1, Prometheus 3.4.1 et Grafana 12.0.1. Les seuls ports publiés par défaut sont HTTP `80`, la console MinIO locale `9001` et la gestion RabbitMQ locale `15672` via la surcharge locale.

Commandes : `make verifier`, `demarrer`, `arreter`, `redemarrer`, `etat`, `journaux`, `initialiser`, `tester`, `sauvegarder`, `restaurer` et `nettoyer`. La suppression des volumes exige le mot `SUPPRIMER`.

Voir l’[architecture](documentation/Architecture-infrastructure.md), l’[installation locale](documentation/Installation-locale.md), l’[exploitation](documentation/Exploitation.md), la [sécurité](documentation/Securite.md), la [supervision](documentation/Supervision.md), les [sauvegardes](documentation/Sauvegarde-restauration.md) et les [arbitrages](documentation/Arbitrages-infrastructure.md).

Les migrations SQL de référence ne sont pas copiées depuis `hydrosea-platform`. Le pipeline applicatif monte un répertoire en lecture seule via `REPERTOIRE_SQL_REFERENCE`; les fichiers `.sql`, triés lexicalement, ne sont appliqués qu’à l’initialisation d’un volume PostgreSQL vierge.
