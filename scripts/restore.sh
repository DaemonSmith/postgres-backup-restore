#!/bin/sh
set -e

echo "Starting restore..."

aws configure set aws_access_key_id "$MINIO_ACCESS_KEY" --profile minio
aws configure set aws_secret_access_key "$MINIO_SECRET_KEY" --profile minio
aws configure set region us-east-1 --profile minio

LATEST=$(aws --endpoint-url "http://$MINIO_ENDPOINT" --profile minio s3 ls s3://backups/ | sort | tail -n 1 | awk '{print $4}')

if [ -z "$LATEST" ]; then
    echo "No backups found"
    exit 1
fi

echo "Restoring from: $LATEST"

aws --endpoint-url "http://$MINIO_ENDPOINT" --profile minio s3 cp "s3://backups/$LATEST" "/tmp/$LATEST"
PGPASSWORD="$POSTGRES_PASSWORD" psql -h "$POSTGRES_HOST" -U "$POSTGRES_USER" -d "$POSTGRES_DB" < "/tmp/$LATEST"

echo "Restore completed"
rm "/tmp/$LATEST"
