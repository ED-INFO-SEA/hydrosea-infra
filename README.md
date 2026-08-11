# Socle d’infrastructure HydroSEA

Environnement local et d’intégration reproductible fondé sur Docker Compose. Ce socle est explicitement interdit en production : `HYDROSEA_ENV=production` bloque son initialisation et son démarrage.

## Démarrage

Prérequis : Docker, Docker Compose, GNU Make et une entrée locale dans le fichier `hosts`.

```sh
cp .env.example .env
# remplacer toutes les valeurs CHANGER_LOCAL_
make initialiser
make tester
```

Services : PostgreSQL/PostGIS 16/3.5, Keycloak 26.2.5, MinIO 2025-04-22, RabbitMQ 4.1.2, Traefik 3.6.16, Prometheus 3.4.1 et Grafana 12.0.1. Le bucket applicatif canonique est `hydrosea-documents`. Les seuls ports publiés par défaut sont HTTP `80`, la console MinIO locale `9001` et la gestion RabbitMQ locale `15672` via la surcharge locale.

Commandes : `make verifier`, `demarrer`, `arreter`, `redemarrer`, `etat`, `journaux`, `initialiser`, `tester`, `sauvegarder`, `restaurer` et `nettoyer`. La suppression des volumes exige le mot `SUPPRIMER`.

Voir l’[architecture](documentation/Architecture-infrastructure.md), l’[installation locale](documentation/Installation-locale.md), l’[exploitation](documentation/Exploitation.md), la [sécurité](documentation/Securite.md), la [supervision](documentation/Supervision.md), les [sauvegardes](documentation/Sauvegarde-restauration.md), la [provenance des images](documentation/Provenance-images.md) et les [arbitrages](documentation/Arbitrages-infrastructure.md).

PostgreSQL sépare les rôles d’administration, d’application, de lecture, de migration, de supervision et de Keycloak. Seul `hydrosea_migration` possède le droit `CREATE` sur la base métier ; `hydrosea_app` conserve uniquement les droits nécessaires à l’exécution. Keycloak possède sa propre base et ne peut pas se connecter à la base métier. Traefik découvre les routes par un proxy Docker en lecture limitée et ne monte jamais le socket Docker.

Les migrations SQL de référence ne sont pas copiées depuis `hydrosea-platform`. Le pipeline applicatif monte un répertoire en lecture seule via `REPERTOIRE_SQL_REFERENCE`; les fichiers `.sql`, triés lexicalement, ne sont appliqués qu’à l’initialisation d’un volume PostgreSQL vierge.
