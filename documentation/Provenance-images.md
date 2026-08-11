# Provenance des images

Ce registre justifie toutes les images exécutées par le socle et ses contrôles. Une mise à jour conserve un tag immuable ou une version précise, vérifie les notes de publication, la licence et la compatibilité, puis repasse le workflow complet.

| Image | Registre et éditeur | Statut | Version | Justification | Risque connu | Licence et documentation |
|---|---|---|---|---|---|---|
| `postgis/postgis:16-3.5` | Docker Hub, projet PostGIS | communautaire reconnue | PostgreSQL 16, PostGIS 3.5 | base géomatique | maintenance conjointe PostgreSQL/PostGIS | GPL/PostgreSQL, documentation PostGIS |
| `prometheuscommunity/postgres-exporter:v0.17.1` | Docker Hub, Prometheus Community | communautaire | 0.17.1 | métriques PostgreSQL | accès aux vues statistiques | Apache-2.0, dépôt prometheus-community/postgres_exporter |
| `quay.io/keycloak/keycloak:26.2.5` | Quay, Keycloak/Red Hat | officielle | 26.2.5 | OAuth2 et JWT local | mode `start-dev` interdit en production | Apache-2.0, documentation Keycloak |
| `quay.io/minio/minio:RELEASE.2025-04-22T22-12-26Z` | Quay, MinIO | officielle | 2025-04-22 | stockage objet S3 local | licence et trajectoire produit à surveiller | AGPL-3.0, documentation MinIO |
| `quay.io/minio/mc:RELEASE.2025-04-16T18-13-26Z` | Quay, MinIO | officielle | 2025-04-16 | initialisation des buckets | droits administratifs ponctuels | AGPL-3.0, documentation MinIO Client |
| `rabbitmq:4.1.2-management-alpine` | Docker Hub, Docker Official Images/RabbitMQ | officielle | 4.1.2 | AMQP et supervision locale | interface de gestion à restreindre | MPL-2.0, documentation RabbitMQ |
| `curlimages/curl:8.14.1` | Docker Hub, projet curl | officielle | 8.14.1 | initialisation RabbitMQ | secrets présents pendant la tâche ponctuelle | curl license, documentation curl |
| `tecnativa/docker-socket-proxy:v0.4.2` | Docker Hub, Tecnativa | communautaire justifiée | 0.4.2 | filtrage en lecture de l’API Docker | lecture des seules métadonnées nécessaires à Traefik ; opérations d’écriture interdites | Apache-2.0, dépôt Tecnativa/docker-socket-proxy |
| `traefik:v3.6.16` | Docker Hub, Docker Official Images/Traefik | officielle | 3.6.16 | point d’entrée local compatible avec l’API Docker 1.44 | dépend de la sécurité du proxy Docker | MIT, documentation Traefik |
| `prom/prometheus:v3.4.1` | Docker Hub, Prometheus | officielle | 3.4.1 | collecte et alertes | conservation locale non redondée | Apache-2.0, documentation Prometheus |
| `grafana/grafana:12.0.1` | Docker Hub, Grafana Labs | officielle | 12.0.1 | tableaux de supervision | compte administrateur local | AGPL-3.0, documentation Grafana |
| `koalaman/shellcheck-alpine:v0.10.0` | Docker Hub, ShellCheck | officielle du projet | 0.10.0 | contrôle Shell | exécutée uniquement en CI | GPL-3.0, shellcheck.net |
| `zricethezav/gitleaks:v8.30.1` | Docker Hub, Gitleaks | officielle du projet | 8.30.1 | détection de secrets | faux positifs à qualifier | MIT, gitleaks.io et dépôt gitleaks/gitleaks |

## Stratégie future

Avant toute mise en production, un scan Trivy ou équivalent sera obligatoire à chaque changement d’image et périodiquement. Les vulnérabilités critiques bloqueront immédiatement; les vulnérabilités élevées exigeront correction ou dérogation datée et motivée. La cadence minimale visée est mensuelle, avec traitement accéléré des alertes critiques. Les signatures, SBOM et attestations seront vérifiées lorsque les éditeurs les publient. Cette chaîne n’est pas encore opérationnelle dans la présente mission.
