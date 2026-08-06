#!/bin/sh
set -eu
psql --set ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<SQL
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE ROLE hydrosea_app LOGIN PASSWORD '$POSTGRES_APP_PASSWORD' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
CREATE ROLE hydrosea_lecture LOGIN PASSWORD '$POSTGRES_LECTURE_PASSWORD' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
CREATE ROLE hydrosea_migration LOGIN PASSWORD '$POSTGRES_MIGRATION_PASSWORD' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
GRANT CONNECT ON DATABASE "$POSTGRES_DB" TO hydrosea_app, hydrosea_lecture, hydrosea_migration;
SQL
if [ -d /sql-reference ]; then
  find /sql-reference -maxdepth 1 -type f -name '*.sql' -print | sort | while read -r script; do
    psql --set ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" --file "$script"
  done
fi

