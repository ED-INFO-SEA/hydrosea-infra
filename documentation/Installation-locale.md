# Installation locale

1. Installer Docker avec Docker Compose et GNU Make.
2. Ajouter dans le fichier `hosts` : `127.0.0.1 auth.hydrosea.local stockage.hydrosea.local api.hydrosea.local app.hydrosea.local grafana.hydrosea.local`.
3. Copier `.env.example` vers `.env`, générer chaque secret avec un générateur cryptographique et remplacer les marqueurs.
4. Exécuter `make initialiser`, puis `make tester`.

URLs : Keycloak `http://auth.hydrosea.local`, stockage `http://stockage.hydrosea.local`, Grafana `http://grafana.hydrosea.local`. Les consoles MinIO et RabbitMQ sont limitées à `127.0.0.1` par la surcharge `docker/compose/local.yaml`.

Pour fournir le modèle SQL, définir `REPERTOIRE_SQL_REFERENCE` vers un répertoire produit par le dépôt de référence ou le pipeline. Aucun script SQL métier n’est dupliqué ici. HTTPS local peut être ajouté avec une autorité locale maîtrisée ; les certificats publics sont hors lot.

