#!/bin/sh
set -e
echo "Starting backup verification at $(date)"
aws configure set aws_access_key_id "$MINIO_ACCESS_KEY" --profile minio
aws configure set aws_secret_access_key "$MINIO_SECRET_KEY" --profile minio
LATEST=$(aws --endpoint-url "http://$MINIO_ENDPOINT" --profile minio s3 ls s3://backups/ | sort | tail -n 1 | awk '{print $4}')
if [ -z "$LATEST" ]; then
    echo "ERROR: No backups found for verification"
    exit 1
fi
echo "Verifying backup: $LATEST"
aws --endpoint-url "http://$MINIO_ENDPOINT" --profile minio s3 cp "s3://backups/$LATEST" "/tmp/verify_$LATEST"
if [ ! -s "/tmp/verify_$LATEST" ]; then
    echo "ERROR: Backup file is empty or corrupted"
    exit 1
fi
echo "Testing SQL syntax..."
head -20 "/tmp/verify_$LATEST" | grep -q "PostgreSQL database dump" || {
    echo "ERROR: File does not appear to be a valid PostgreSQL dump"
    exit 1
}
BACKUP_SIZE=$(wc -c < "/tmp/verify_$LATEST")
if [ "$BACKUP_SIZE" -lt 1000 ]; then
    echo "ERROR: Backup file too small ($BACKUP_SIZE bytes)"
    exit 1
fi
echo "SUCCESS: Backup verified ($BACKUP_SIZE bytes)"
rm "/tmp/verify_$LATEST"
