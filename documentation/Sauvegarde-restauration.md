# Sauvegarde et restauration

`make sauvegarder` produit un `pg_dump` personnalisé horodaté, une somme SHA-256 et un journal. La rétention locale est définie par `RETENTION_SAUVEGARDES_JOURS`. `scripts/verifier-sauvegarde-postgresql.sh` contrôle la somme, restaure dans une base temporaire, vérifie PostGIS puis supprime cette base. La restauration d’une base existante refuse d’agir sans `--confirmer-ecrasement`.

Objectifs initiaux de développement : point de reprise de 24 heures et temps de reprise de 4 heures, à valider avant production. L’administrateur d’environnement exécute et contrôle les sauvegardes ; le responsable de service valide les restaurations. La sauvegarde physique continue, l’archivage hors site, le chiffrement et les exercices périodiques sont requis avant production mais hors lot.

