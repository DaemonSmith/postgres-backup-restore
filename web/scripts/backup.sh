#!/bin/sh
set -e
echo "Starting backup at $(date)..."
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="backup_${TIMESTAMP}.sql"
echo "Creating database dump..."
PGPASSWORD="$POSTGRES_PASSWORD" pg_dump -h "$POSTGRES_HOST" -U "$POSTGRES_USER" -d "$POSTGRES_DB" > "/tmp/$BACKUP_FILE"
if [ ! -s "/tmp/$BACKUP_FILE" ]; then
    echo "ERROR: Database dump failed or is empty"
    exit 1
fi
DUMP_SIZE=$(wc -c < "/tmp/$BACKUP_FILE")
echo "Database dump created: $DUMP_SIZE bytes"
echo "Configuring MinIO..."
aws configure set aws_access_key_id "$MINIO_ACCESS_KEY" --profile minio
aws configure set aws_secret_access_key "$MINIO_SECRET_KEY" --profile minio
aws configure set region us-east-1 --profile minio
echo "Uploading to storage..."
aws --endpoint-url "http://$MINIO_ENDPOINT" --profile minio s3 mb s3://backups 2>/dev/null || true
aws --endpoint-url "http://$MINIO_ENDPOINT" --profile minio s3 cp "/tmp/$BACKUP_FILE" s3://backups/
echo "Verifying upload..."
UPLOADED_SIZE=$(aws --endpoint-url "http://$MINIO_ENDPOINT" --profile minio s3 ls "s3://backups/$BACKUP_FILE" | awk '{print $3}')
if [ "$UPLOADED_SIZE" != "$DUMP_SIZE" ]; then
    echo "ERROR: Upload verification failed. Local: $DUMP_SIZE, Remote: $UPLOADED_SIZE"
    exit 1
fi
echo "SUCCESS: Backup completed and verified: $BACKUP_FILE ($DUMP_SIZE bytes)"
rm "/tmp/$BACKUP_FILE"
