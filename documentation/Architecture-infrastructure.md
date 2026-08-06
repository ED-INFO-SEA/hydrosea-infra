# Architecture de l’infrastructure

## Portée

Le socle fournit un environnement local et d’intégration. Il sépare le réseau frontal, le réseau de données interne et le réseau de supervision interne. PostgreSQL, AMQP et les métriques ne sont pas publiés sur l’hôte.

```mermaid
flowchart LR
    U[Poste local] -->|HTTP 80| T[Traefik]
    T --> K[Keycloak]
    T --> M[MinIO]
    T --> G[Grafana]
    K --> P[(PostgreSQL et PostGIS)]
    A[API future] -.-> P
    A -.-> R[RabbitMQ]
    A -.-> M
    X[Prometheus] --> E[Exportateur PostgreSQL]
    X --> R
    X --> T
    G --> X
```

## Réseaux, flux et dépendances

| Réseau | Membres principaux | Exposition |
|---|---|---|
| `frontal` | Traefik, Keycloak, MinIO, Grafana | Traefik publie HTTP 80 |
| `donnees` | PostgreSQL, Keycloak, MinIO, RabbitMQ | interne |
| `supervision` | Prometheus, Grafana, exportateurs, Traefik | interne |

Les contrôles de santé ordonnent PostgreSQL avant Keycloak, MinIO avant son initialisation, RabbitMQ avant la création de l’utilisateur applicatif, et Prometheus avant Grafana. Les données utilisent cinq volumes nommés. Les limites CPU/mémoire restent à calibrer selon les postes et sont donc documentées comme arbitrage, sans fausse valeur de production.

Traefik réserve `api.hydrosea.local` et `app.hydrosea.local` aux futurs services, sans les déployer. Aucun Kubernetes, cloud, réplication ou haute disponibilité n’est introduit.

