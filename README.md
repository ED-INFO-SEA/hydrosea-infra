# HydroSEA — Infrastructure

> **Une donnée. Un territoire. Une histoire.**

Ce dépôt contient l’infrastructure, les configurations de déploiement et les éléments d’exploitation d’HydroSEA.

## Périmètre prévu

- Docker Compose pour les environnements locaux et d’intégration ;
- PostgreSQL et PostGIS ;
- gestion des identités et des accès ;
- stockage documentaire compatible S3 ;
- messagerie asynchrone ;
- proxy inverse et certificats ;
- supervision, métriques, journaux et alertes ;
- sauvegarde, restauration et reprise d’activité ;
- déploiements Kubernetes lorsqu’ils seront nécessaires.

## Principes

- aucun secret n’est versionné ;
- les configurations sont reproductibles ;
- les environnements sont décrits comme du code ;
- la sécurité, la sauvegarde et l’observabilité sont intégrées dès le départ ;
- les choix d’infrastructure respectent les décisions du dépôt `ED-INFO-SEA/hydrosea-platform`.

## Dépôts associés

- `hydrosea-platform` : spécifications et architecture ;
- `hydrosea-app` : application.

## Statut

Initialisation du socle d’infrastructure.
