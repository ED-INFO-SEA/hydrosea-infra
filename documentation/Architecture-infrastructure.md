# Architecture de l’infrastructure

## Portée

Le socle fournit uniquement les environnements local et d’intégration. PostgreSQL, AMQP, le proxy Docker et les métriques ne publient aucun port sur l’hôte.

```mermaid
flowchart LR
    U[Poste local] -->|HTTP 80| T[Traefik]
    T --> K[Keycloak]
    T --> M[MinIO]
    T --> G[Grafana]
    K -->|base dédiée| P[(PostgreSQL et PostGIS)]
    D[Proxy Docker restreint] -->|lecture API Docker| T
    S[/Socket Docker/] --> D
    X[Prometheus] --> E[Exportateur PostgreSQL]
    X --> R[RabbitMQ]
    X --> T
    G --> X
```

## Matrice des flux réseau

| Réseau | Membres | Flux autorisé | Exposition |
|---|---|---|---|
| `frontal` | Traefik, Keycloak, MinIO, Grafana | HTTP routé | Traefik publie 80 |
| `base_donnees` | PostgreSQL, Keycloak | JDBC vers la base Keycloak dédiée | interne |
| `identite` | Keycloak | extension future des services d’identité | interne |
| `messagerie` | RabbitMQ et son initialisation | AMQP/API de gestion interne | interne |
| `stockage` | MinIO et son initialisation | S3 interne | interne |
| `supervision` | PostgreSQL, exportateur, RabbitMQ, Prometheus, Grafana, Traefik | collecte de métriques | interne |
| `docker_proxy` | proxy Docker, Traefik | lecture des conteneurs, réseaux et services | interne |

Le proxy Docker est le seul conteneur qui monte le socket, en lecture seule. Les appels d’écriture, secrets, volumes, exécution et système sont désactivés. L’image génère sa configuration HAProxy dans son système de fichiers au démarrage et ne permet donc pas de rendre celui-ci intégralement non inscriptible. Cette exception est circonscrite par `no-new-privileges`, les systèmes de fichiers temporaires `/run` et `/tmp`, le réseau interne dédié et l’absence de port hôte. Le risque résiduel est la visibilité des métadonnées Docker et d’éventuelles variables d’environnement exposées par l’API des conteneurs; ces restrictions en réduisent la surface sans l’annuler.

Les données utilisent cinq volumes nommés. Aucun Kubernetes, cloud, réplication ou haute disponibilité n’est introduit.
