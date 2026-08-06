# Supervision

Prometheus conserve sept jours localement et collecte PostgreSQL par l’utilisateur dédié `hydrosea_supervision`, membre de `pg_monitor` mais sans écriture ni création. Il collecte aussi RabbitMQ, Traefik et sa propre disponibilité. La cible future de l’API est préparée. Les alertes couvrent l’indisponibilité PostgreSQL/RabbitMQ, l’espace PostgreSQL, un rythme de publication élevé, une cible absente et les erreurs Traefik 5xx.

Grafana est provisionné sans inscription publique avec Prometheus et un tableau synthétique maîtrisé dans ce dépôt. Les vues PostgreSQL, RabbitMQ et Traefik sont obtenues à partir des séries exposées et seront enrichies après définition des seuils. Aucun tableau externe non maîtrisé n’est importé.

La notification des alertes, la supervision mutualisée, les seuils de production et la centralisation des journaux restent à arbitrer.
