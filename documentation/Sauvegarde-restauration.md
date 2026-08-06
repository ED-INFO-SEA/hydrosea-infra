# Sauvegarde et restauration

`make sauvegarder` produit un `pg_dump` personnalisé horodaté, une somme SHA-256 et un journal. La rétention locale est définie par `RETENTION_SAUVEGARDES_JOURS`. Toute restauration exige la somme `<sauvegarde>.sha256`, la vérifie avant PostgreSQL et journalise le résultat. Une sauvegarde ancienne sans somme exige l’option exceptionnelle `--accepter-sans-somme`; une somme invalide est toujours refusée.

Le nom cible doit respecter `^[a-z][a-z0-9_]{0,62}$`. Les espaces, apostrophes, points-virgules, tirets initiaux, options simulées et noms trop longs sont refusés avant toute commande. Une base existante exige en plus `--confirmer-ecrasement`; les outils reçoivent `--` ou une option nommée afin que la cible ne soit jamais interprétée comme une option.

Objectifs initiaux de développement : point de reprise de 24 heures et temps de reprise de 4 heures, à valider avant production. L’administrateur d’environnement exécute et contrôle les sauvegardes ; le responsable de service valide les restaurations. La sauvegarde physique continue, l’archivage hors site, le chiffrement et les exercices périodiques sont requis avant production mais hors lot.
