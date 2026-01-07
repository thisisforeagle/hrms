#!/bin/bash

# HRMS Deployment Script for Ubuntu 22.04
# This script automates the deployment of Frappe HRMS on a fresh Ubuntu server
# Tested on: DigitalOcean, Hetzner Cloud, AWS Lightsail

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
FRAPPE_USER="frappe"
FRAPPE_BRANCH="version-16"
ERPNEXT_BRANCH="version-16"
HRMS_BRANCH="develop"
BENCH_PATH="/home/${FRAPPE_USER}/frappe-bench"

echo -e "${GREEN}=====================================${NC}"
echo -e "${GREEN}   HRMS Deployment Script${NC}"
echo -e "${GREEN}=====================================${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}ERROR: Please run as root (sudo)${NC}"
    exit 1
fi

# Prompt for configuration
read -p "Enter site name (e.g., yourcompany.local): " SITE_NAME
read -sp "Enter MariaDB root password: " MARIADB_ROOT_PASSWORD
echo ""
read -sp "Enter Frappe Administrator password: " ADMIN_PASSWORD
echo ""
read -p "Enter your email for SSL certificate: " EMAIL
echo ""

echo -e "${YELLOW}Starting installation...${NC}"

# Step 1: Update system
echo -e "${GREEN}[1/10] Updating system packages...${NC}"
apt update && apt upgrade -y

# Step 2: Install required packages
echo -e "${GREEN}[2/10] Installing dependencies...${NC}"
apt install -y \
    python3-dev python3-pip python3-setuptools python3-venv \
    software-properties-common mariadb-server mariadb-client \
    redis-server nginx supervisor \
    curl git build-essential \
    libffi-dev libssl-dev libmysqlclient-dev \
    libcups2-dev fonts-cantarell xvfb libfontconfig

# Step 3: Install Node.js 18
echo -e "${GREEN}[3/10] Installing Node.js 18...${NC}"
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt install -y nodejs

# Install yarn
npm install -g yarn

# Step 4: Install wkhtmltopdf (for PDF generation)
echo -e "${GREEN}[4/10] Installing wkhtmltopdf...${NC}"
wget -q https://github.com/wkhtmltopdf/packaging/releases/download/0.12.6.1-2/wkhtmltox_0.12.6.1-2.jammy_amd64.deb
apt install -y ./wkhtmltox_0.12.6.1-2.jammy_amd64.deb
rm wkhtmltox_0.12.6.1-2.jammy_amd64.deb

# Step 5: Configure MariaDB
echo -e "${GREEN}[5/10] Configuring MariaDB...${NC}"

# Set root password
mysql -u root <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

# Configure MariaDB for Frappe
cat > /etc/mysql/mariadb.conf.d/frappe.cnf <<EOF
[mysqld]
character-set-client-handshake = FALSE
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

# Performance settings for 4GB RAM
innodb_buffer_pool_size = 1G
max_connections = 100
query_cache_size = 32M
query_cache_type = 1

[mysql]
default-character-set = utf8mb4
EOF

systemctl restart mariadb

# Step 6: Create frappe user
echo -e "${GREEN}[6/10] Creating frappe user...${NC}"
if ! id "${FRAPPE_USER}" &>/dev/null; then
    useradd -m -s /bin/bash ${FRAPPE_USER}
    echo "${FRAPPE_USER} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${FRAPPE_USER}
fi

# Step 7: Install bench as frappe user
echo -e "${GREEN}[7/10] Installing Frappe Bench...${NC}"
su - ${FRAPPE_USER} <<EOF
set -e

# Install bench CLI
pip3 install frappe-bench

# Initialize bench
bench init --frappe-branch ${FRAPPE_BRANCH} frappe-bench

cd frappe-bench

# Create new site
bench new-site ${SITE_NAME} \
    --mariadb-root-password '${MARIADB_ROOT_PASSWORD}' \
    --admin-password '${ADMIN_PASSWORD}'

# Download and install ERPNext
bench get-app --branch ${ERPNEXT_BRANCH} erpnext
bench --site ${SITE_NAME} install-app erpnext

# Download and install HRMS
bench get-app --branch ${HRMS_BRANCH} hrms https://github.com/frappe/hrms
bench --site ${SITE_NAME} install-app hrms

# Build frontend assets
cd apps/hrms/frontend
yarn install
yarn build

cd ../roster
yarn install
yarn build

cd ${BENCH_PATH}
bench build

# Enable scheduler
bench --site ${SITE_NAME} enable-scheduler
EOF

# Step 8: Setup production
echo -e "${GREEN}[8/10] Configuring production environment...${NC}"
su - ${FRAPPE_USER} <<EOF
cd frappe-bench
sudo bench setup production ${FRAPPE_USER} --yes
EOF

# Step 9: Setup firewall
echo -e "${GREEN}[9/10] Configuring firewall...${NC}"
ufw --force enable
ufw allow 22    # SSH
ufw allow 80    # HTTP
ufw allow 443   # HTTPS

# Step 10: Final touches
echo -e "${GREEN}[10/10] Finalizing installation...${NC}"
supervisorctl restart all
systemctl restart nginx

echo ""
echo -e "${GREEN}=====================================${NC}"
echo -e "${GREEN}   Installation Complete!${NC}"
echo -e "${GREEN}=====================================${NC}"
echo ""
echo -e "Site URL: http://$(curl -s ifconfig.me)"
echo -e "Site Name: ${SITE_NAME}"
echo -e "Username: Administrator"
echo -e "Password: ${ADMIN_PASSWORD}"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo -e "1. Point your domain to this server's IP: $(curl -s ifconfig.me)"
echo -e "2. Setup SSL: sudo su - ${FRAPPE_USER} -c 'cd frappe-bench && bench setup lets-encrypt ${SITE_NAME}'"
echo -e "3. Access Admin Portal: http://$(curl -s ifconfig.me)/app"
echo -e "4. Access Employee Portal: http://$(curl -s ifconfig.me)/hrms"
echo ""
echo -e "${GREEN}Deployment successful!${NC}"
