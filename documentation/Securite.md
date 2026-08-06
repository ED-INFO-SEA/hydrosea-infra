# Sécurité

Pour le local et l’intégration seulement, les secrets sont fournis par `.env`, absent de Git. `.env.example` ne contient que des marqueurs. Les secrets sont distincts par service et les tests refusent leur présence complète dans les journaux. `HYDROSEA_ENV=production` bloque le socle.

La cible future impose un coffre de secrets, des fichiers montés ou le mécanisme natif de l’orchestrateur, la rotation et la révocation, la journalisation des accès et une séparation entre détenteur du coffre, exploitant et application.

Les services appliquent `no-new-privileges`, les réseaux sont segmentés et seuls les ports nécessaires sont publiés. PostgreSQL distingue administration, application, lecture, migration, supervision et propriétaire Keycloak. Traefik accède à l’API Docker uniquement par un proxy filtré. Le socket est monté en lecture seule et les opérations d’écriture de l’API sont désactivées. Le système de fichiers du proxy reste inscriptible parce que l’image y génère sa configuration HAProxy au démarrage; cette exception est documentée dans [Architecture-infrastructure.md](Architecture-infrastructure.md). RabbitMQ distingue administration et application. Aucun compte `guest` ni inscription publique n’est admis.

Les images sont recensées dans [Provenance-images.md](Provenance-images.md) et les actions GitHub sont épinglées par SHA. Avant production : analyse de vulnérabilités, attestations, chiffrement, HTTPS, centralisation expurgée des journaux et durcissement complémentaire.
