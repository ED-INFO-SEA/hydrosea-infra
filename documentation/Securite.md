# Sécurité

Les secrets sont fournis par `.env`, absent de Git. `.env.example` ne contient que des marqueurs. Les secrets doivent être générés aléatoirement, distincts par service et renouvelés après départ, exposition ou échéance définie. La production utilisera un coffre de secrets et une injection éphémère.

Les services appliquent `no-new-privileges`, les configurations sont montées en lecture seule, les réseaux de données et supervision sont internes et seuls les ports nécessaires sont publiés. PostgreSQL distingue administration, application, lecture et migration. RabbitMQ distingue administration et application. Keycloak distingue API, application web et administration technique. Aucun compte `guest` ni inscription publique n’est admis.

Les images sont officielles ou publiées par le projet concerné et figées. Avant production : analyse de vulnérabilités, signature des images, chiffrement des volumes, HTTPS, centralisation expurgée des journaux, coffre de secrets, matrice d’accès et durcissement complémentaire des capacités Linux.

