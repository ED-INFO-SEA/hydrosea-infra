# Arbitrages d’infrastructure

| Point | Contexte et options | Recommandation | Impacts | Décision avant |
|---|---|---|---|---|
| Docker Compose ou Kubernetes | simplicité locale ou orchestration distribuée | Compose pour ce lot | faible coût, pas de haute disponibilité | conception production |
| Keycloak ou fournisseur externe | maîtrise interne ou service délégué | Keycloak local, réévaluer en production | exploitation d’une identité | choix hébergement |
| RabbitMQ ou autre courtier | AMQP, Kafka ou service géré | RabbitMQ pour les événements transactionnels | exploitation et reprise | implémentation diffuseur |
| MinIO ou S3 externe | stockage local ou objet géré | MinIO local, interface S3 portable | migration possible | production documentaire |
| Traefik ou autre proxy | dynamique Docker ou équipement existant | Traefik local | configuration simple | architecture cible |
| Sauvegarde logique ou physique | portabilité ou faible point de reprise | logique maintenant, physique future | objectif de reprise limité | production |
| Haute disponibilité PostgreSQL | instance ou grappe | aucune en local | interruption acceptée localement | production |
| Chiffrement des volumes | hôte, volume ou application | chiffrement d’hôte local, volume géré futur | gestion de clés | données réelles |
| Gestion des secrets | `.env`, coffre interne ou service géré | `.env` local/intégration seulement; coffre obligatoire ensuite | rotation, révocation et audit | toute conception production |
| Journalisation centralisée | fichiers bornés ou plateforme | journaux JSON locaux | diagnostic limité | exploitation production |
| Supervision locale ou mutualisée | pile dédiée ou plateforme commune | locale pour validation | pas d’astreinte | intégration durable |
| Séparation des environnements | surcharge ou dépôts distincts | variables et surcharges contrôlées | risque de dérive à tester | création préproduction |
| Hébergement interne ou infogéré | compétences, coûts, souveraineté | étude comparative | responsabilités et niveaux de service | marché d’hébergement |
| Ressources conteneurs | limites uniformes ou profils de poste | mesurer avant fixation | évite des limites arbitraires | intégration partagée |
| Proxy Docker | socket direct, proxy filtré ou fournisseur statique | proxy filtré pour ce lot | métadonnées Docker encore visibles | architecture production |
| Chaîne d’approvisionnement | scan, signature et attestations | Trivy ou équivalent, seuil critique bloquant | maintenance et dérogations | toute production |
