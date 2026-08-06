#!/bin/sh
set -eu
mc alias set local http://minio:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD"
mc mb --ignore-existing local/documents-metier local/exports local/sauvegardes-applicatives
mc version enable local/documents-metier
mc version enable local/exports
mc admin user add local "$MINIO_APP_USER" "$MINIO_APP_PASSWORD"
mc admin policy attach local readwrite --user "$MINIO_APP_USER"
