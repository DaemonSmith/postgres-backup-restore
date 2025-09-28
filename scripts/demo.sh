#!/bin/bash

echo "🚀 Backup & Restore Demo"
echo "========================"
echo ""

echo "🌐 URLs:"
echo "Dashboard:    http://localhost:8080"
echo "MinIO:        http://localhost:9001 (admin/password123)"
echo ""

echo "🔧 Demo Commands:"
echo ""
echo "# Run backup:"
echo "docker exec backup-service /scripts/backup.sh"
echo ""
echo "# Verify backup:"
echo "docker exec backup-service /scripts/verify-backups.sh"
echo ""
echo "# Show data:"
echo "docker exec backup-postgres psql -U demo_user -d demo_db -c 'SELECT * FROM users;'"
echo ""
echo "# Delete data (simulate disaster):"
echo "docker exec backup-postgres psql -U demo_user -d demo_db -c 'DELETE FROM users;'"
echo ""
echo "# Restore data:"
echo "docker exec backup-service /scripts/restore.sh"
echo ""

# Quick health check
if docker ps | grep -q backup-postgres; then
    echo "✅ Services are running"
else
    echo "❌ Services not running. Run: docker compose up -d"
fi
