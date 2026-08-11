#!/bin/sh
set -eu
psql --set ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  --set=base_metier="$POSTGRES_DB" --set=supervision_user="$POSTGRES_SUPERVISION_USER" \
  --set=supervision_password="$POSTGRES_SUPERVISION_PASSWORD" --set=keycloak_db="$KEYCLOAK_DB" \
  --set=keycloak_user="$KEYCLOAK_DB_USER" --set=keycloak_password="$KEYCLOAK_DB_PASSWORD" \
  --set=app_password="$POSTGRES_APP_PASSWORD" --set=lecture_password="$POSTGRES_LECTURE_PASSWORD" \
  --set=migration_password="$POSTGRES_MIGRATION_PASSWORD" <<'SQL'
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE ROLE hydrosea_app LOGIN PASSWORD :'app_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
CREATE ROLE hydrosea_lecture LOGIN PASSWORD :'lecture_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
CREATE ROLE hydrosea_migration LOGIN PASSWORD :'migration_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
CREATE ROLE :"supervision_user" LOGIN PASSWORD :'supervision_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
GRANT pg_monitor TO :"supervision_user";
REVOKE CONNECT ON DATABASE :"base_metier" FROM PUBLIC;
GRANT CONNECT ON DATABASE :"base_metier" TO hydrosea_app, hydrosea_lecture, hydrosea_migration, :"supervision_user";
REVOKE CREATE ON DATABASE :"base_metier" FROM PUBLIC, hydrosea_app, hydrosea_lecture, :"supervision_user";
GRANT CREATE ON DATABASE :"base_metier" TO hydrosea_migration;
CREATE ROLE :"keycloak_user" LOGIN PASSWORD :'keycloak_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
CREATE DATABASE :"keycloak_db" OWNER :"keycloak_user" ENCODING 'UTF8' TEMPLATE template0;
REVOKE CONNECT ON DATABASE :"keycloak_db" FROM PUBLIC;
GRANT CONNECT ON DATABASE :"keycloak_db" TO :"keycloak_user";
SQL
if [ -d /sql-reference ]; then
  find /sql-reference -maxdepth 1 -type f -name '*.sql' -print | sort | while read -r script; do
    psql --set ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" --file "$script"
  done
fi
