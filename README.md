# Dockerized Postgres Backup & Restore

**Automated database backups with lightning-fast restore using Docker, PostgreSQL, and MinIO S3-compatible storage.**

## 🚨 The Problem

Businesses lose critical data every day due to:
- **Hardware failures** - Servers crash without warning
- **Human error** - Accidental deletions happen  
- **Security attacks** - Ransomware encrypts databases
- **Slow recovery** - Traditional backups take hours to restore

**Real impact**: Every hour of downtime costs businesses $5,600 on average. A single data loss can cost millions.

## ✅ The Solution

This automated backup system provides:
- **🤖 Zero-touch backups** - Fully automated, no manual work
- **⚡ 30-second restore** - Get your data back in under a minute
- **🔒 Reliable storage** - S3-compatible object storage (AWS,MinIO)
- **✅ Verified backups** - Every backup is automatically tested
- **🗄️ Smart cleanup** - Keeps 30 days, removes old backups automatically
- **📊 Easy monitoring** - Visual dashboard shows backup status

## Business Benefits

- **Prevent costly downtime** - Restore in seconds, not hours
- **Meet compliance** - Automated retention meets regulations
- **Save money** - Intelligent storage management reduces costs  
- **Peace of mind** - Know your data is always protected
- **Scale easily** - Works for small apps to large databases

## 🚀 Quick Start

### What You Need
- Docker and Docker Compose installed
- 2GB free disk space
- Ports 5432, 8080, 9000, 9001 available

### Get Started (3 steps)
```bash
# 1. Start all services
docker compose up -d

# 2. Check everything is working
./scripts/demo.sh

# 3. Open the dashboard
Dashboard:    http://localhost:8080
MinIO:        http://localhost:9001 (admin/password123)
```

### Automation

Backup Automation (Cron Schedule)
```bash 

#Runs automatically every day at 2:00 AM
BACKUP_SCHEDULE=0 2 * * *

# You can change this in docker-compose.yml:
# 0 6 * * * = 6:00 AM daily  
# 0 */6 * * * = Every 6 hours
# 0 2 * * 1 = Mondays at 2 AM only
```
#### Backup Testing (2-Level Verification)
Level 1: Immediate (every backup)

✅ Checks dump file isn't empty
✅ Verifies upload completed successfully
✅ Compares local vs remote file sizes
✅ Confirms it's a valid PostgreSQL dump

Level 2: Weekly (Sundays at 3 AM)

✅ Downloads latest backup
✅ Tests file integrity
✅ Validates SQL syntax
✅ Checks minimum file size requirements

#### View Automation Status

```bash

Check cron is running
docker exec backup-service ps aux | grep crond

# Manual verification test
docker exec backup-service /scripts/verify-backups.sh
```

#### Customize the Schedule

```bash 
# Edit docker-compose.yml to change timing:
environment:
  - BACKUP_SCHEDULE=0 6 * * *  # 6 AM instead of 2 AM
  - BACKUP_SCHEDULE=0 */12 * * *  # Every 12 hours
  - BACKUP_SCHEDULE=0 2 * * 1-5  # Weekdays only
  ```