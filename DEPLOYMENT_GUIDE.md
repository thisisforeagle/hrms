# HRMS Deployment Guide

## 🚨 IMPORTANT: Architecture Understanding

### This is NOT a Traditional Frontend + Backend App

**This HRMS is built on Frappe Framework**, which means:

❌ **CANNOT use**:
- Netlify/Vercel for frontend (the Vue apps are served BY Frappe)
- Firebase/Supabase as the database (requires MariaDB)
- Separate frontend/backend deployment

✅ **MUST deploy**:
- Complete Frappe stack (Python backend + MariaDB + Redis)
- Vue/Ionic apps are built and served by Frappe
- Everything runs as a monolithic application

**Think of it like WordPress**, not like React + Firebase.

---

## Infrastructure Requirements

### Minimum Requirements (60 employees):

| Component | Requirement | Why |
|-----------|-------------|-----|
| **CPU** | 2 vCPU | Python app server + background workers |
| **RAM** | 4 GB | MariaDB (2GB) + Frappe (1.5GB) + Redis (500MB) |
| **Storage** | 20 GB SSD | Database + file attachments + logs |
| **Database** | MariaDB 10.8+ | Frappe requirement (MySQL compatible) |
| **Cache** | Redis | Session management + background jobs |
| **Python** | 3.10+ | Frappe v16 requirement |
| **Node.js** | 18+ | Build frontend assets |

### Expected Load (60 employees):
- **Concurrent users**: 10-15 (not all employees use it simultaneously)
- **Database size**: ~500 MB - 2 GB (with attachments)
- **File storage**: ~5-10 GB (expense receipts, documents)
- **API requests**: ~100-200 requests/hour during business hours

---

## Deployment Options (Ranked by Cost)

### Option 1: Frappe Cloud (RECOMMENDED) ⭐

**Best for**: Non-technical teams, fastest setup

**Provider**: [https://frappecloud.com](https://frappecloud.com)

**Pricing** (as of 2026):
- **Starter**: $10/month (1 site, 2GB storage)
- **Standard**: $25/month (1 site, 10GB storage, backups)
- **Business**: $50/month (1 site, 50GB storage, priority support)

**For 60 employees**: **$25/month** (Standard plan)

**Pros**:
- ✅ Zero DevOps required
- ✅ Automatic backups
- ✅ SSL certificates included
- ✅ One-click updates
- ✅ Built-in monitoring
- ✅ Managed by Frappe team (creators of the framework)

**Cons**:
- ❌ Slightly more expensive than DIY
- ❌ Less control over infrastructure

**Setup Time**: **15 minutes**

---

### Option 2: DigitalOcean Droplet (BEST VALUE) 💰

**Best for**: Budget-conscious with basic DevOps knowledge

**Provider**: [DigitalOcean](https://www.digitalocean.com)

**Pricing**:
- **Droplet (4GB RAM, 2 vCPU, 80GB SSD)**: $24/month
- **Managed Database (MariaDB 1GB RAM)**: $15/month
- **Managed Redis (256MB)**: FREE with droplet OR $15/month (managed)
- **Backups**: $4.80/month (20% of droplet cost)
- **Total**: **$28-48/month** (depending on managed services)

**For 60 employees**: **$28-35/month** (DIY Redis) or **$48/month** (fully managed)

**Pros**:
- ✅ Very cost-effective
- ✅ Good performance
- ✅ Simple UI
- ✅ Excellent documentation
- ✅ Automated backups available
- ✅ Can start small and scale

**Cons**:
- ❌ Requires manual setup (1-2 hours)
- ❌ You manage updates
- ❌ Basic Linux knowledge needed

**Setup Time**: **1-2 hours**

---

### Option 3: Hetzner Cloud (CHEAPEST) 🏆

**Best for**: Maximum cost savings, EU-based

**Provider**: [Hetzner Cloud](https://www.hetzner.com/cloud)

**Pricing**:
- **CX21 (4GB RAM, 2 vCPU, 40GB SSD)**: €5.83/month (~$6.50/month)
- **Backups**: €1.17/month
- **Total**: **$7-8/month**

**For 60 employees**: **$8/month**

**Pros**:
- ✅ **Extremely cheap** (1/3 the cost of DigitalOcean)
- ✅ Excellent performance
- ✅ EU data centers (GDPR compliant)
- ✅ Great network

**Cons**:
- ❌ Requires full manual setup
- ❌ Limited managed services
- ❌ EU-only data centers (higher latency for US/Asia)
- ❌ Payment requires credit card or PayPal

**Setup Time**: **2-3 hours**

---

### Option 4: AWS Lightsail (SCALABLE)

**Best for**: Companies planning to scale beyond 100 employees

**Provider**: [AWS Lightsail](https://aws.amazon.com/lightsail/)

**Pricing**:
- **4GB RAM instance**: $20/month
- **Managed Database (1GB)**: $15/month
- **Backups**: Included
- **Total**: **$35/month**

**For 60 employees**: **$35/month**

**Pros**:
- ✅ Easy to scale
- ✅ AWS ecosystem integration
- ✅ Reliable infrastructure
- ✅ Good documentation

**Cons**:
- ❌ More expensive than Hetzner
- ❌ AWS complexity if you need advanced features

**Setup Time**: **1-2 hours**

---

### Option 5: Render.com (MODERN ALTERNATIVE)

**Best for**: Developers familiar with Docker/Git deployments

**Provider**: [Render.com](https://render.com)

**Pricing**:
- **Web Service (4GB RAM)**: $25/month
- **PostgreSQL**: $7/month (⚠️ Need to modify Frappe for PostgreSQL support)
- **Redis**: $10/month
- **Total**: **$42/month**

**For 60 employees**: **$42/month**

**⚠️ Warning**: Frappe officially supports MariaDB/MySQL only. PostgreSQL support is experimental.

**Pros**:
- ✅ Modern Git-based deployments
- ✅ Auto-deploy from Git
- ✅ Great DX (Developer Experience)

**Cons**:
- ❌ More expensive
- ❌ Frappe + PostgreSQL compatibility issues
- ❌ Limited control

**Setup Time**: **2-3 hours** (with Docker)

---

## Recommended Choice

### For 60 Employees:

**🏆 Best Overall: Hetzner Cloud ($8/month)**
- If you have basic DevOps skills
- EU-based company (GDPR)
- Want to save maximum cost

**⭐ Best for Non-Technical: Frappe Cloud ($25/month)**
- Zero DevOps overhead
- Professional support
- Peace of mind

**💰 Best Value with Support: DigitalOcean ($28-35/month)**
- Balance of cost and convenience
- Good community support
- Easier than Hetzner, cheaper than Frappe Cloud

---

## Deployment Architecture

### Production Setup:

```
┌─────────────────────────────────────────────────────────────┐
│                      Internet (HTTPS)                        │
└───────────────────────────┬─────────────────────────────────┘
                            │
                   ┌────────▼────────┐
                   │  Nginx/Caddy    │ ← SSL Termination
                   │  (Reverse Proxy)│
                   └────────┬────────┘
                            │
          ┌─────────────────┼─────────────────┐
          │                 │                 │
    ┌─────▼─────┐   ┌──────▼──────┐   ┌─────▼─────┐
    │  Frappe   │   │   Frappe    │   │   Frappe  │
    │  Web      │   │   Worker    │   │  Socket   │
    │  (Port    │   │  (Background│   │   .io     │
    │   8000)   │   │    Jobs)    │   │  (Port    │
    └─────┬─────┘   └──────┬──────┘   │   9000)   │
          │                │           └─────┬─────┘
          └────────────────┼─────────────────┘
                           │
          ┌────────────────┼────────────────┐
          │                │                │
    ┌─────▼─────┐   ┌──────▼──────┐   ┌────▼────┐
    │  MariaDB  │   │    Redis    │   │  Files  │
    │  (Port    │   │   (Port     │   │ Storage │
    │   3306)   │   │    6379)    │   │  (Disk) │
    └───────────┘   └─────────────┘   └─────────┘
```

### What Users Access:

1. **Admin/HR Manager** → `https://yourcompany.com/app` (Frappe Desk)
2. **Employees (Desktop)** → `https://yourcompany.com/hrms` (Vue App)
3. **Employees (Mobile)** → `https://yourcompany.com/hrms` (Ionic PWA)

**All served from the same Frappe instance.**

---

## Step-by-Step Deployment Guide

### OPTION 1: Frappe Cloud (Easiest)

#### Step 1: Sign Up
```bash
# Go to: https://frappecloud.com/
# Click "Get Started"
# Create account with email
```

#### Step 2: Create Site
```bash
# In Frappe Cloud dashboard:
# 1. Click "New Site"
# 2. Enter site name: yourcompany.frappe.cloud
# 3. Select plan: Standard ($25/month)
# 4. Wait 5-10 minutes for provisioning
```

#### Step 3: Install HRMS
```bash
# In site dashboard:
# 1. Go to "Apps" tab
# 2. Click "Install App"
# 3. Search for "ERPNext" → Install (required dependency)
# 4. Search for "HRMS" → Install
# 5. Wait 5-10 minutes
```

#### Step 4: Initial Setup
```bash
# 1. Visit: https://yourcompany.frappe.cloud
# 2. Login with credentials from email
# 3. Run Setup Wizard:
#    - Company Name
#    - Country (for tax/payroll settings)
#    - Currency
#    - Fiscal Year
# 4. Complete wizard
```

#### Step 5: Configure HRMS
```bash
# 1. Go to: HR Settings
# 2. Configure features (see FEATURE_CONFIGURATION_GUIDE.md)
# 3. Create employee records
# 4. Set up leave types, departments, etc.
```

#### Step 6: Access URLs
```bash
# Admin Portal: https://yourcompany.frappe.cloud/app
# Employee Portal: https://yourcompany.frappe.cloud/hrms
# Mobile PWA: Same URL, install via browser "Add to Home Screen"
```

**✅ DONE! Total time: ~30 minutes**

---

### OPTION 2: DigitalOcean Droplet (Manual Setup)

#### Prerequisites:
- DigitalOcean account
- Domain name (optional but recommended)
- Basic Linux CLI knowledge

#### Step 1: Create Droplet

```bash
# 1. Login to DigitalOcean
# 2. Create Droplet:
#    - Image: Ubuntu 22.04 LTS
#    - Plan: Basic
#    - CPU Options: Regular (2 vCPU, 4GB RAM, 80GB SSD) - $24/month
#    - Datacenter: Choose closest to your location
#    - Authentication: SSH Key (recommended) or Password
#    - Hostname: hrms-production
# 3. Enable backups (+$4.80/month)
# 4. Create Droplet
```

#### Step 2: Initial Server Setup

```bash
# SSH into your droplet
ssh root@YOUR_DROPLET_IP

# Update system
apt update && apt upgrade -y

# Create a new user (don't use root)
adduser frappe
usermod -aG sudo frappe

# Switch to frappe user
su - frappe
```

#### Step 3: Install Frappe Bench

```bash
# Install required packages
sudo apt install -y \
    python3-dev python3-pip python3-venv \
    software-properties-common mariadb-server \
    redis-server nginx supervisor \
    curl git build-essential

# Install Node.js 18
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# Install yarn
sudo npm install -g yarn

# Install wkhtmltopdf (for PDF generation)
wget https://github.com/wkhtmltopdf/packaging/releases/download/0.12.6.1-2/wkhtmltox_0.12.6.1-2.jammy_amd64.deb
sudo apt install -y ./wkhtmltox_0.12.6.1-2.jammy_amd64.deb

# Install bench CLI
sudo pip3 install frappe-bench
```

#### Step 4: Setup MariaDB

```bash
# Secure MariaDB installation
sudo mysql_secure_installation
# Answer prompts:
# - Set root password: YES (choose a strong password)
# - Remove anonymous users: YES
# - Disallow root login remotely: NO (needed for bench)
# - Remove test database: YES
# - Reload privilege tables: YES

# Configure MariaDB for Frappe
sudo nano /etc/mysql/mariadb.conf.d/50-server.cnf

# Add these lines under [mysqld] section:
[mysqld]
character-set-client-handshake = FALSE
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

[mysql]
default-character-set = utf8mb4

# Restart MariaDB
sudo systemctl restart mariadb
```

#### Step 5: Initialize Frappe Bench

```bash
# Create bench directory
cd ~
bench init --frappe-branch version-16 frappe-bench
cd frappe-bench

# Create a new site
bench new-site yourcompany.local \
    --mariadb-root-password YOUR_MARIADB_ROOT_PASSWORD \
    --admin-password YOUR_ADMIN_PASSWORD

# Download and install ERPNext (required dependency)
bench get-app --branch version-16 erpnext
bench --site yourcompany.local install-app erpnext

# Download and install HRMS
bench get-app --branch develop hrms https://github.com/frappe/hrms
bench --site yourcompany.local install-app hrms
```

#### Step 6: Build Frontend Assets

```bash
# Build the Vue/Ionic apps
cd ~/frappe-bench/apps/hrms/frontend
yarn install
yarn build

# Build roster app
cd ~/frappe-bench/apps/hrms/roster
yarn install
yarn build

# Build Frappe assets
cd ~/frappe-bench
bench build
```

#### Step 7: Setup Production

```bash
# Enable scheduler (for background jobs)
bench --site yourcompany.local enable-scheduler

# Setup production config
sudo bench setup production frappe

# Setup Nginx with SSL (if you have a domain)
sudo bench setup nginx
sudo bench setup supervisor

# If you have a domain, get Let's Encrypt SSL:
sudo bench setup lets-encrypt yourcompany.com

# Restart services
sudo supervisorctl restart all
sudo systemctl restart nginx
```

#### Step 8: Configure Firewall

```bash
# Setup UFW firewall
sudo ufw allow 22    # SSH
sudo ufw allow 80    # HTTP
sudo ufw allow 443   # HTTPS
sudo ufw enable
```

#### Step 9: Access Your Site

**If using domain:**
```
Admin Portal: https://yourcompany.com/app
Employee Portal: https://yourcompany.com/hrms
```

**If using IP (temporary):**
```
Admin Portal: http://YOUR_DROPLET_IP/app
Employee Portal: http://YOUR_DROPLET_IP/hrms
```

**Default Credentials:**
- Username: `Administrator`
- Password: `YOUR_ADMIN_PASSWORD` (from Step 5)

**✅ DONE! Total time: ~2 hours**

---

### OPTION 3: Hetzner Cloud (Cheapest)

#### Step 1: Create Server

```bash
# 1. Go to: https://console.hetzner.cloud/
# 2. Create Project: "HRMS Production"
# 3. Add Server:
#    - Location: Nuremberg/Helsinki/Falkenstein (EU)
#    - Image: Ubuntu 22.04
#    - Type: CX21 (2 vCPU, 4GB RAM, 40GB SSD) - €5.83/month
#    - SSH Key: Add your SSH key
#    - Name: hrms-prod
# 4. Create Server
# 5. Enable Backups (+€1.17/month) in server settings
```

#### Step 2-9: Follow Same Steps as DigitalOcean

The setup process is identical to DigitalOcean (Steps 2-9 above).

**✅ DONE! Total time: ~2 hours**

---

## Domain Setup (Recommended)

### Option A: Use Existing Domain

If you have a domain (e.g., `yourcompany.com`):

```bash
# 1. Go to your domain registrar (GoDaddy, Namecheap, etc.)
# 2. Add DNS A Record:
#    Type: A
#    Name: hrms (or @)
#    Value: YOUR_SERVER_IP
#    TTL: 3600
# 3. Wait 5-60 minutes for DNS propagation
# 4. Run Let's Encrypt on server:
sudo bench setup lets-encrypt hrms.yourcompany.com
```

### Option B: Free Subdomain

Use Frappe Cloud's free subdomain:
- `yourcompany.frappe.cloud` (automatic with Frappe Cloud)

Or use a free DNS service:
- [FreeDNS](https://freedns.afraid.org/) - Free subdomains
- [Duck DNS](https://www.duckdns.org/) - Free dynamic DNS

---

## Mobile PWA Setup

The Ionic app is already configured as a PWA (Progressive Web App).

### For Employees:

#### iOS (iPhone/iPad):
1. Open Safari browser
2. Go to `https://yourcompany.com/hrms`
3. Tap **Share** button (square with arrow)
4. Tap **Add to Home Screen**
5. Tap **Add**

#### Android:
1. Open Chrome browser
2. Go to `https://yourcompany.com/hrms`
3. Tap **Menu** (three dots)
4. Tap **Add to Home Screen**
5. Tap **Add**

The app will now work offline and receive push notifications (if configured).

---

## Push Notifications Setup (Optional)

The app already has Firebase Cloud Messaging (FCM) integrated.

### Step 1: Create Firebase Project

```bash
# 1. Go to: https://console.firebase.google.com/
# 2. Create New Project: "HRMS Notifications"
# 3. Disable Google Analytics (not needed)
# 4. Create Project
```

### Step 2: Get FCM Credentials

```bash
# 1. In Firebase Console → Project Settings
# 2. Go to "Cloud Messaging" tab
# 3. Under "Web Push Certificates", click "Generate Key Pair"
# 4. Copy the "Key Pair" (vapidKey)
# 5. Go to "General" tab → "Your apps" → Add "Web App"
# 6. Register app, copy the firebaseConfig object
```

### Step 3: Configure in HRMS

```bash
# Edit frontend Firebase config:
# File: ~/frappe-bench/apps/hrms/frontend/src/firebase.js

# Replace with your Firebase config:
const firebaseConfig = {
  apiKey: "YOUR_API_KEY",
  authDomain: "YOUR_PROJECT.firebaseapp.com",
  projectId: "YOUR_PROJECT_ID",
  storageBucket: "YOUR_PROJECT.appspot.com",
  messagingSenderId: "YOUR_SENDER_ID",
  appId: "YOUR_APP_ID"
}

# Rebuild frontend:
cd ~/frappe-bench/apps/hrms/frontend
yarn build
cd ~/frappe-bench
bench build
```

### Step 4: Configure Server Key

```bash
# In Frappe desk:
# 1. Go to "Push Notification Settings"
# 2. Add Firebase Server Key (from Firebase Console)
# 3. Save
```

**FCM is FREE** for unlimited notifications.

---

## SSL/HTTPS Setup

### Automatic (Let's Encrypt):

```bash
# If you have a domain:
sudo bench setup lets-encrypt yourcompany.com

# Follow prompts:
# - Enter email for renewal notifications
# - Agree to terms
# - Certificate auto-renews every 90 days
```

### Manual (Cloudflare):

If using Cloudflare for DNS:
1. Cloudflare automatically provides SSL (Free)
2. Set SSL mode to "Flexible" or "Full"
3. No server-side SSL needed

---

## Backup Strategy

### Automatic Backups:

```bash
# Enable daily backups (stored locally)
bench --site yourcompany.local backup \
    --with-files \
    --backup-path ~/backups

# Add to crontab for daily backups:
crontab -e

# Add this line (backup at 2 AM daily):
0 2 * * * cd ~/frappe-bench && bench --site yourcompany.local backup --with-files
```

### Offsite Backups:

#### Option A: DigitalOcean Spaces (S3-compatible)

```bash
# Install boto3
pip install boto3

# Configure s3 backups in site_config.json:
bench --site yourcompany.local set-config s3_backup_enabled 1
bench --site yourcompany.local set-config s3_backup_bucket "your-bucket-name"
bench --site yourcompany.local set-config s3_backup_access_key "YOUR_ACCESS_KEY"
bench --site yourcompany.local set-config s3_backup_secret_key "YOUR_SECRET_KEY"
bench --site yourcompany.local set-config s3_backup_region_name "nyc3"
bench --site yourcompany.local set-config s3_backup_endpoint_url "https://nyc3.digitaloceanspaces.com"
```

**Cost**: ~$5/month for 250GB storage

#### Option B: Rclone to Google Drive/Dropbox (FREE)

```bash
# Install rclone
sudo apt install rclone

# Configure rclone (follow interactive setup)
rclone config

# Create backup script:
nano ~/backup-to-cloud.sh

#!/bin/bash
cd ~/frappe-bench
bench --site yourcompany.local backup --with-files
rclone sync ~/frappe-bench/sites/yourcompany.local/private/backups gdrive:hrms-backups

# Make executable:
chmod +x ~/backup-to-cloud.sh

# Add to crontab:
0 3 * * * ~/backup-to-cloud.sh
```

**Cost**: FREE (Google Drive 15GB free, Dropbox 2GB free)

---

## Performance Optimization

### For 60 Employees:

#### 1. Enable Caching

```bash
# In site_config.json:
bench --site yourcompany.local set-config redis_cache "redis://localhost:6379"
bench --site yourcompany.local set-config redis_queue "redis://localhost:6379/1"
```

#### 2. Optimize MariaDB

```bash
# Edit MariaDB config:
sudo nano /etc/mysql/mariadb.conf.d/50-server.cnf

# Add/modify these settings:
[mysqld]
innodb_buffer_pool_size = 1G    # 50-70% of available RAM
max_connections = 100
query_cache_size = 32M
query_cache_type = 1

# Restart MariaDB:
sudo systemctl restart mariadb
```

#### 3. Enable Gunicorn Workers

```bash
# Edit supervisor config:
sudo nano /etc/supervisor/conf.d/frappe-bench.conf

# Change workers from 2 to 4:
command=/home/frappe/frappe-bench/env/bin/gunicorn \
    --workers 4 \
    --bind 127.0.0.1:8000 \
    ...

# Restart:
sudo supervisorctl reload
```

#### 4. Enable Gzip Compression

```bash
# Edit Nginx config:
sudo nano /etc/nginx/nginx.conf

# Add in http block:
gzip on;
gzip_types text/plain text/css application/json application/javascript text/xml;
gzip_min_length 1000;

# Restart:
sudo systemctl restart nginx
```

---

## Monitoring & Maintenance

### Health Checks:

```bash
# Check all services:
sudo supervisorctl status

# Check logs:
bench --site yourcompany.local watch  # Real-time logs
tail -f ~/frappe-bench/logs/web.error.log

# Database size:
bench --site yourcompany.local mariadb
MariaDB> SELECT table_schema "Database",
    ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) "Size (MB)"
    FROM information_schema.TABLES
    GROUP BY table_schema;
```

### Update HRMS:

```bash
# Update all apps:
cd ~/frappe-bench
bench update

# Update only HRMS:
bench update --app hrms

# Migrate database:
bench --site yourcompany.local migrate

# Rebuild assets:
bench build

# Restart:
sudo supervisorctl restart all
```

### Security Updates:

```bash
# Monthly security updates:
sudo apt update
sudo apt upgrade -y
sudo apt autoremove -y

# After updates, reboot if kernel updated:
sudo reboot
```

---

## Cost Comparison Summary

### Monthly Costs (60 Employees):

| Option | Setup Time | Monthly Cost | Annual Cost | Effort |
|--------|-----------|--------------|-------------|---------|
| **Frappe Cloud** | 15 min | $25 | $300 | ⭐ Minimal |
| **DigitalOcean (DIY)** | 2 hours | $28 | $336 | ⭐⭐ Low |
| **DigitalOcean (Managed)** | 1 hour | $48 | $576 | ⭐ Low |
| **Hetzner Cloud** | 2 hours | $8 | $96 | ⭐⭐⭐ Medium |
| **AWS Lightsail** | 2 hours | $35 | $420 | ⭐⭐ Low |
| **Render.com** | 3 hours | $42 | $504 | ⭐⭐⭐ Medium |

### Additional Costs:

| Item | Cost | Required? |
|------|------|-----------|
| **Domain Name** | $12/year | Recommended |
| **SSL Certificate** | FREE (Let's Encrypt) | Yes |
| **Email Sending** | FREE (100/day) or $5/mo (unlimited) | Optional |
| **Offsite Backups** | FREE (Google Drive) or $5/mo (S3) | Recommended |
| **Monitoring** | FREE (UptimeRobot) | Optional |

### Total Cost Recommendations:

**🏆 Cheapest Option: Hetzner Cloud**
- Server: $8/month
- Domain: $1/month
- Backups: FREE (Google Drive via rclone)
- **Total: $9/month ($108/year)**

**⭐ Best Value: Frappe Cloud**
- All-in-one: $25/month
- Includes backups, SSL, monitoring
- **Total: $25/month ($300/year)**

**💰 DIY Option: DigitalOcean**
- Droplet: $24/month
- Backups: $4.80/month
- Domain: $1/month
- **Total: $30/month ($360/year)**

---

## Scaling Beyond 60 Employees

### 100-200 Employees:

**Upgrade to:**
- **CPU**: 4 vCPU
- **RAM**: 8 GB
- **Storage**: 40 GB SSD

**Costs:**
- Hetzner CX31: $13/month
- DigitalOcean: $48/month
- Frappe Cloud: $50/month

### 200-500 Employees:

**Upgrade to:**
- **CPU**: 8 vCPU
- **RAM**: 16 GB
- **Storage**: 80 GB SSD
- **Separate database server**

**Costs:**
- Hetzner CX41: $28/month
- DigitalOcean: $96/month
- Frappe Cloud: $100/month

### 500+ Employees:

Consider:
- Load balancing with multiple app servers
- Dedicated database server
- CDN for static assets
- Enterprise support

---

## Troubleshooting

### Common Issues:

#### 1. "Site not found"
```bash
# Check bench sites:
bench --site yourcompany.local migrate
bench use yourcompany.local
bench restart
```

#### 2. "500 Internal Server Error"
```bash
# Check logs:
tail -f ~/frappe-bench/logs/web.error.log

# Restart services:
sudo supervisorctl restart all
```

#### 3. "Database connection failed"
```bash
# Check MariaDB:
sudo systemctl status mariadb
sudo systemctl restart mariadb

# Test connection:
bench --site yourcompany.local mariadb
```

#### 4. "Frontend not loading"
```bash
# Rebuild assets:
cd ~/frappe-bench
bench build --hard-link
bench clear-cache
sudo supervisorctl restart all
```

#### 5. "Mobile app not installing"
```bash
# Check if HTTPS is enabled (required for PWA):
# PWA requires HTTPS (except localhost)
sudo bench setup lets-encrypt yourcompany.com
```

---

## Post-Deployment Checklist

### Day 1:
- ✅ Site accessible via HTTPS
- ✅ Admin login working
- ✅ Employee portal accessible
- ✅ Mobile PWA installable
- ✅ SSL certificate valid
- ✅ Backups scheduled

### Week 1:
- ✅ Create employee records (60 employees)
- ✅ Configure HR Settings
- ✅ Set up leave types
- ✅ Configure departments/branches
- ✅ Set up approval workflows
- ✅ Train HR team
- ✅ Test leave application flow
- ✅ Test expense claim flow
- ✅ Test attendance check-in

### Month 1:
- ✅ Monitor performance
- ✅ Verify backups are working
- ✅ Check disk space usage
- ✅ Review access logs
- ✅ Gather employee feedback
- ✅ Fine-tune configurations
- ✅ Document custom processes

---

## Support & Resources

### Official Documentation:
- Frappe Framework: https://frappeframework.com/docs
- HRMS Documentation: https://docs.erpnext.com/docs/user/manual/en/human-resources
- Frappe Forum: https://discuss.frappe.io/

### Community:
- Frappe Discord: https://discord.gg/frappe
- GitHub Issues: https://github.com/frappe/hrms/issues
- Stack Overflow: Tag `frappe` or `erpnext`

### Professional Support:
- Frappe Cloud Support: support@frappe.io
- Certified Partners: https://frappe.io/partners

---

## Final Recommendation

### For Your Use Case (60 Employees):

**🏆 Best Overall Choice: Hetzner Cloud ($8/month)**

**Why:**
1. ✅ Extremely cost-effective ($96/year vs $300-576/year)
2. ✅ Excellent performance (European infrastructure)
3. ✅ Scales easily to 200+ employees
4. ✅ GDPR compliant (EU data centers)
5. ✅ Setup time: 2 hours (one-time)

**Alternative if non-technical: Frappe Cloud ($25/month)**
- Zero DevOps required
- Professional support included
- $300/year is still very affordable for 60 employees (~$5/employee/year)

---

**Total Setup Time**: 2-3 hours (one-time)
**Monthly Cost**: $8-25/month depending on option
**Annual Cost**: $96-300/year

This is significantly cheaper than commercial HRMS solutions (typically $5-15/employee/month = $3,600-10,800/year for 60 employees).

---

**Next Steps:**
1. Choose deployment option (recommended: Hetzner Cloud or Frappe Cloud)
2. Follow step-by-step guide above
3. Refer to FEATURE_CONFIGURATION_GUIDE.md for feature setup
4. Train HR team and employees
5. Go live!

