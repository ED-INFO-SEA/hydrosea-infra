# Installation locale

1. Installer Docker avec Docker Compose et GNU Make.
2. Ajouter dans le fichier `hosts` : `127.0.0.1 auth.hydrosea.local stockage.hydrosea.local api.hydrosea.local app.hydrosea.local grafana.hydrosea.local`.
3. Copier `.env.example` vers `.env`, générer chaque secret avec un générateur cryptographique et remplacer les marqueurs.
4. Exécuter `make initialiser`, puis `make tester`.

Conserver `HYDROSEA_ENV=local`, ou utiliser `integration` dans une exécution isolée. La valeur `production` est bloquée parce que les secrets sont injectés par variables et que Keycloak emploie `start-dev`.

URLs : Keycloak `http://auth.hydrosea.local`, stockage `http://stockage.hydrosea.local`, Grafana `http://grafana.hydrosea.local`. Les consoles MinIO et RabbitMQ sont limitées à `127.0.0.1` par la surcharge `docker/compose/local.yaml`.

Pour fournir le modèle SQL, définir `REPERTOIRE_SQL_REFERENCE` vers un répertoire produit par le dépôt de référence ou le pipeline. Aucun script SQL métier n’est dupliqué ici. HTTPS local peut être ajouté avec une autorité locale maîtrisée ; les certificats publics sont hors lot.

Les variables `KEYCLOAK_DB`, `KEYCLOAK_DB_USER` et `KEYCLOAK_DB_PASSWORD` pilotent la base d’identité dédiée. `POSTGRES_SUPERVISION_USER` et `POSTGRES_SUPERVISION_PASSWORD` alimentent uniquement l’exportateur.
