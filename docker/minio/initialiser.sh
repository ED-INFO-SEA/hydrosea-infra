#!/bin/sh
set -eu
mc alias set local http://minio:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD"
mc mb --ignore-existing local/hydrosea-documents local/exports local/sauvegardes-applicatives
mc version enable local/hydrosea-documents
mc version enable local/exports
mc admin user add local "$MINIO_APP_USER" "$MINIO_APP_PASSWORD"
cat >/tmp/politique-hydrosea-app.json <<'JSON'
{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":["s3:GetBucketLocation","s3:ListBucket","s3:ListBucketMultipartUploads"],"Resource":["arn:aws:s3:::hydrosea-documents"]},{"Effect":"Allow","Action":["s3:GetObject","s3:PutObject","s3:DeleteObject","s3:AbortMultipartUpload","s3:ListMultipartUploadParts"],"Resource":["arn:aws:s3:::hydrosea-documents/*"]}]}
JSON
mc admin policy create local hydrosea-app /tmp/politique-hydrosea-app.json
mc admin policy attach local hydrosea-app --user "$MINIO_APP_USER"
