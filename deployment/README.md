# HRMS Deployment Scripts

This directory contains automated deployment scripts and configurations for deploying the HRMS application.

## Available Deployment Methods

### 1. Automated Shell Script (Recommended for Ubuntu)

**File**: `setup-server.sh`

Fully automated deployment script for Ubuntu 22.04 servers (DigitalOcean, Hetzner, AWS Lightsail).

**Usage**:
```bash
# 1. SSH into your fresh Ubuntu server
ssh root@YOUR_SERVER_IP

# 2. Download the script
wget https://raw.githubusercontent.com/frappe/hrms/develop/deployment/setup-server.sh

# 3. Make it executable
chmod +x setup-server.sh

# 4. Run it
sudo ./setup-server.sh

# Follow the prompts to configure:
# - Site name
# - MariaDB root password
# - Admin password
# - Email for SSL certificate
```

**What it does**:
- ✅ Installs all dependencies (Python, Node.js, MariaDB, Redis, Nginx)
- ✅ Configures MariaDB for production
- ✅ Creates frappe user
- ✅ Installs Frappe Bench
- ✅ Installs ERPNext + HRMS
- ✅ Builds frontend assets (Vue + Ionic apps)
- ✅ Sets up production environment
- ✅ Configures firewall
- ✅ Sets up Nginx reverse proxy

**Time**: ~20-30 minutes (automated)

---

### 2. Docker Compose (Alternative)

**File**: `docker-compose.production.yml`

Container-based deployment using Docker.

**Prerequisites**:
- Docker Engine 20.10+
- Docker Compose 2.0+

**Usage**:
```bash
# 1. Install Docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER

# 2. Install Docker Compose
sudo apt install docker-compose-plugin

# 3. Clone the repository
git clone https://github.com/frappe/hrms.git
cd hrms/deployment

# 4. Configure environment
cp .env.example .env
nano .env  # Edit with your settings

# 5. Start services
docker-compose -f docker-compose.production.yml up -d

# 6. Create site
docker exec -it hrms-frappe bench new-site yourcompany.local \
    --mariadb-root-password YOUR_PASSWORD \
    --admin-password YOUR_ADMIN_PASSWORD

# 7. Install apps
docker exec -it hrms-frappe bench --site yourcompany.local install-app erpnext
docker exec -it hrms-frappe bench --site yourcompany.local install-app hrms
```

**What it includes**:
- ✅ MariaDB 10.8 container
- ✅ Redis 7 container
- ✅ Frappe backend container
- ✅ Nginx reverse proxy
- ✅ Background workers
- ✅ Scheduler for cron jobs
- ✅ Health checks for all services

**Time**: ~15-20 minutes

---

## Post-Deployment Steps

### 1. Setup SSL Certificate (Let's Encrypt)

```bash
# After pointing your domain to the server IP:
sudo su - frappe
cd frappe-bench
bench setup lets-encrypt yourcompany.com
```

### 2. Configure Backups

```bash
# Enable daily backups
sudo su - frappe
cd frappe-bench
crontab -e

# Add this line:
0 2 * * * cd ~/frappe-bench && bench --site yourcompany.local backup --with-files
```

### 3. Setup Email (for notifications)

```bash
# In Frappe Desk:
# 1. Go to "Email Account" DocType
# 2. Create new Email Account:
#    - Email ID: noreply@yourcompany.com
#    - SMTP Server: smtp.gmail.com
#    - SMTP Port: 587
#    - Use TLS: Yes
#    - Username: your-email@gmail.com
#    - Password: your-app-password
# 3. Set as default for HR notifications in HR Settings
```

### 4. Configure Push Notifications (Optional)

See main DEPLOYMENT_GUIDE.md for Firebase Cloud Messaging setup.

---

## Maintenance Commands

### Update HRMS

```bash
sudo su - frappe
cd frappe-bench
bench update
bench --site yourcompany.local migrate
bench build
sudo supervisorctl restart all
```

### Backup Manually

```bash
sudo su - frappe
cd frappe-bench
bench --site yourcompany.local backup --with-files
```

### Restore from Backup

```bash
sudo su - frappe
cd frappe-bench
bench --site yourcompany.local restore \
    --mariadb-root-password YOUR_PASSWORD \
    /path/to/backup.sql.gz
```

### Check Logs

```bash
# Real-time logs
bench --site yourcompany.local watch

# Error logs
tail -f ~/frappe-bench/logs/web.error.log

# Worker logs
tail -f ~/frappe-bench/logs/worker.error.log
```

### Restart Services

```bash
# Restart all
sudo supervisorctl restart all

# Restart specific service
sudo supervisorctl restart frappe-bench-web:
sudo supervisorctl restart frappe-bench-workers:
```

---

## Troubleshooting

### Service not starting

```bash
# Check status
sudo supervisorctl status

# View logs
sudo supervisorctl tail frappe-bench-web: stdout
```

### Database connection issues

```bash
# Check MariaDB
sudo systemctl status mariadb
sudo systemctl restart mariadb

# Test connection
bench --site yourcompany.local mariadb
```

### Nginx errors

```bash
# Check config
sudo nginx -t

# Restart
sudo systemctl restart nginx

# View logs
sudo tail -f /var/log/nginx/error.log
```

### Out of memory

```bash
# Check memory usage
free -h

# Restart services to free memory
sudo supervisorctl restart all
```

---

## Security Checklist

- ✅ Change default passwords
- ✅ Enable SSL/HTTPS
- ✅ Configure firewall (UFW)
- ✅ Setup automated backups
- ✅ Keep system updated (apt update && apt upgrade)
- ✅ Use strong MariaDB passwords
- ✅ Disable root SSH login (optional)
- ✅ Enable fail2ban (optional)

---

## Support

For detailed deployment instructions, see: `../DEPLOYMENT_GUIDE.md`

For issues, open a GitHub issue: https://github.com/frappe/hrms/issues
