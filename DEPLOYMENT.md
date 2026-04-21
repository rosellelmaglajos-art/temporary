# LDU System - Production Deployment Guide

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Deployment Options](#deployment-options)
3. [Option 1: Traditional Deployment (PM2)](#option-1-traditional-deployment-pm2)
4. [Option 2: Docker Deployment](#option-2-docker-deployment)
5. [Option 3: Systemd Service](#option-3-systemd-service)
6. [SSL/TLS Setup](#ssltls-setup)
7. [Monitoring & Maintenance](#monitoring--maintenance)
8. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### System Requirements
- **OS**: Ubuntu 20.04+ / CentOS 8+ / Debian 10+ / Windows Server 2019+
- **RAM**: Minimum 2GB (4GB recommended)
- **CPU**: 2 cores minimum
- **Storage**: 10GB minimum
- **Internet**: Required for package installation

### Software Requirements
- **Node.js**: v16+ (https://nodejs.org/)
- **Python**: 3.8+ (https://www.python.org/)
- **MongoDB**: 4.4+ (https://www.mongodb.com/)
- **Nginx** or **Apache** (optional, recommended for production)
- **Git** (for version control)

### Installation Commands

#### Ubuntu/Debian
```bash
# Update package manager
sudo apt-get update && sudo apt-get upgrade -y

# Install Node.js (18.x)
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install Python 3.10
sudo apt-get install -y python3 python3-pip python3-venv

# Install MongoDB
curl -fsSL https://www.mongodb.org/static/pgp/server-6.0.asc | sudo apt-key add -
echo "deb [ arch=amd64,arm64 ] https://repo.mongodb.org/apt/ubuntu focal/mongodb-org/6.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-6.0.list
sudo apt-get update
sudo apt-get install -y mongodb-org

# Install Nginx
sudo apt-get install -y nginx

# Install Git
sudo apt-get install -y git
```

#### macOS
```bash
# Using Homebrew
brew install node python mongodb-community nginx

# Or using MacPorts
sudo port install nodejs python310 mongodb
```

#### Windows
Download installers from official websites or use package managers:
```powershell
# Using Chocolatey
choco install nodejs python mongodb nginx
```

---

## Deployment Options

Choose one of the three deployment methods:

| Option | Complexity | Best For | Pros | Cons |
|--------|-----------|----------|------|------|
| **PM2** | Low | Small servers, dev/test | Easy setup, lightweight | Manual management |
| **Docker** | Medium | Modern deployments | Containerized, scalable | Requires Docker knowledge |
| **Systemd** | Medium | Linux servers | Native Linux integration | Linux only |

---

## Option 1: Traditional Deployment (PM2)

### Step 1: Clone the Repository
```bash
git clone <your-repo-url> /opt/ldu-system
cd /opt/ldu-system
```

### Step 2: Configure Environment

#### Backend Configuration
```bash
# Copy and edit backend production environment
cp backend/.env.production.example backend/.env.production
nano backend/.env.production
```

**Edit these critical values:**
```env
MONGO_URL=mongodb://localhost:27017
DB_NAME=ldu_db_production
JWT_SECRET=generate_a_strong_random_string_here_minimum_32_characters
ADMIN_EMAIL=your-admin@example.com
ADMIN_PASSWORD=your_strong_password_123!@#
FRONTEND_URL=https://your-domain.com
```

#### Frontend Configuration
```bash
# Copy and edit frontend production environment
cp frontend/.env.production.example frontend/.env.production
nano frontend/.env.production
```

**Edit these values:**
```env
REACT_APP_BACKEND_URL=https://your-domain.com/api
REACT_APP_NAME=LDU System
```

### Step 3: Install Global Dependencies

```bash
# Install PM2 globally
sudo npm install -g pm2

# Install Node build tools
npm install -g node-gyp
```

### Step 4: Ensure MongoDB is Running

```bash
# Start MongoDB service
sudo systemctl start mongod
sudo systemctl enable mongod

# Verify MongoDB is running
mongo --eval "db.adminCommand('ping')"
```

### Step 5: Install Backend Dependencies

```bash
cd /opt/ldu-system/backend

# Create Python virtual environment
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install Python packages
pip install -r requirements.txt
```

### Step 6: Install Frontend Dependencies

```bash
cd /opt/ldu-system/frontend

# Install Node dependencies
npm install

# Build for production
npm run build
```

### Step 7: Deploy with PM2

```bash
cd /opt/ldu-system

# Start applications using PM2
pm2 start ecosystem.config.js --env production

# Make PM2 start on boot
pm2 startup
pm2 save

# Verify applications are running
pm2 status
pm2 logs
```

### Step 8: Configure Nginx as Reverse Proxy

```bash
# Copy Nginx configuration
sudo cp nginx.conf /etc/nginx/sites-available/ldu-system

# Enable site
sudo ln -s /etc/nginx/sites-available/ldu-system /etc/nginx/sites-enabled/

# Test Nginx configuration
sudo nginx -t

# Restart Nginx
sudo systemctl restart nginx
```

### PM2 Management Commands

```bash
# View all processes
pm2 status
pm2 list
pm2 ls

# View logs
pm2 logs
pm2 logs ldu-backend
pm2 logs ldu-frontend
pm2 logs --lines 100

# Monitor resources
pm2 monit

# Restart applications
pm2 restart all
pm2 restart ldu-backend

# Stop applications
pm2 stop all
pm2 stop ldu-backend

# Delete from PM2
pm2 delete all
pm2 delete ldu-backend

# Save current setup
pm2 save

# Resurrect saved setup
pm2 resurrect
```

---

## Option 2: Docker Deployment

### Prerequisites
- Docker 20.10+
- Docker Compose 2.0+

### Installation

#### Ubuntu/Debian
```bash
# Install Docker
sudo apt-get update
sudo apt-get install -y docker.io docker-compose-plugin

# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker
```

### Step 1: Prepare Configuration

```bash
# Copy environment files
cp backend/.env.production.example backend/.env.production
cp frontend/.env.production.example frontend/.env.production

# Edit configurations
nano backend/.env.production
nano frontend/.env.production
```

### Step 2: Build and Start Containers

```bash
cd /opt/ldu-system

# Build images
docker compose build

# Start services
docker compose up -d

# View logs
docker compose logs -f

# View specific service logs
docker compose logs -f backend
docker compose logs -f frontend
```

### Step 3: Verify Deployment

```bash
# Check running containers
docker compose ps

# Test backend health
curl http://localhost:8000/api/auth/me

# Access frontend
curl http://localhost:3000
```

### Docker Management Commands

```bash
# View containers
docker compose ps
docker ps

# View logs
docker compose logs
docker compose logs -f backend
docker compose logs backend --tail 50

# Stop services
docker compose stop
docker compose stop backend

# Start services
docker compose start
docker compose start backend

# Restart services
docker compose restart
docker compose restart backend

# Remove containers
docker compose down
docker compose down -v  # Also remove volumes

# Execute commands in container
docker compose exec backend bash
docker compose exec frontend sh

# View resource usage
docker stats
```

---

## Option 3: Systemd Service

### Create Backend Service

Create `/etc/systemd/system/ldu-backend.service`:

```ini
[Unit]
Description=LDU System Backend
After=network.target mongodb.service
Wants=mongodb.service

[Service]
Type=notify
User=ldu-user
Group=ldu-user
WorkingDirectory=/opt/ldu-system/backend
Environment="PATH=/opt/ldu-system/backend/venv/bin"
EnvironmentFile=/opt/ldu-system/backend/.env.production
ExecStart=/opt/ldu-system/backend/venv/bin/uvicorn server:app --host 0.0.0.0 --port 8000 --workers 4
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

### Create Frontend Service

Create `/etc/systemd/system/ldu-frontend.service`:

```ini
[Unit]
Description=LDU System Frontend
After=network.target

[Service]
Type=simple
User=ldu-user
Group=ldu-user
WorkingDirectory=/opt/ldu-system/frontend
EnvironmentFile=/opt/ldu-system/frontend/.env.production
ExecStart=/usr/bin/npm start
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

### Enable and Start Services

```bash
# Reload systemd daemon
sudo systemctl daemon-reload

# Enable services to start on boot
sudo systemctl enable ldu-backend.service
sudo systemctl enable ldu-frontend.service

# Start services
sudo systemctl start ldu-backend.service
sudo systemctl start ldu-frontend.service

# View status
sudo systemctl status ldu-backend.service
sudo systemctl status ldu-frontend.service

# View logs
sudo journalctl -u ldu-backend.service -f
sudo journalctl -u ldu-frontend.service -f
```

---

## SSL/TLS Setup

### Using Let's Encrypt (Free SSL)

```bash
# Install Certbot
sudo apt-get install -y certbot python3-certbot-nginx

# Get SSL certificate
sudo certbot certonly --nginx -d your-domain.com

# Auto-renewal
sudo systemctl enable certbot.timer
sudo systemctl start certbot.timer

# Verify certificate
sudo certbot certificates
```

### Update Nginx Configuration

The `nginx.conf` file already includes SSL configuration. Update:
- `server_name your-domain.com www.your-domain.com` - Your domain
- SSL certificate paths - Should match Let's Encrypt paths

### Test SSL Configuration

```bash
# Test Nginx configuration
sudo nginx -t

# Test SSL certificate
openssl s_client -connect your-domain.com:443

# SSL Labs test
# Visit: https://www.ssllabs.com/ssltest/
```

---

## Monitoring & Maintenance

### Health Checks

```bash
# Backend health
curl -i http://your-domain.com/api/auth/me

# Frontend accessibility
curl -i http://your-domain.com

# MongoDB connectivity
mongo --eval "db.adminCommand('ping')"
```

### Log Management

```bash
# Rotate logs to prevent disk fill
sudo apt-get install -y logrotate

# Create logrotate config at /etc/logrotate.d/ldu-system
/opt/ldu-system/logs/*.log {
    daily
    rotate 14
    compress
    delaycompress
    missingok
    notifempty
}
```

### Backup Strategy

```bash
# Backup MongoDB database
mongodump --out /backups/mongodb/$(date +%Y%m%d)

# Backup application files
tar -czf /backups/ldu-system-$(date +%Y%m%d).tar.gz /opt/ldu-system

# Automated backup script (cron)
# Add to crontab: 0 2 * * * /opt/ldu-system/backup.sh
```

### Performance Monitoring

```bash
# System resources
top -b -n 1 | head -20
free -h
df -h

# Nginx connections
ss -tuln | grep -E ':(3000|8000|80|443)'
curl http://localhost:8000/metrics  # if metrics exposed

# Process status
ps aux | grep -E 'node|python|nginx'

# Network traffic
nethogs
iftop
```

---

## Troubleshooting

### 1. Port Already in Use

```bash
# Find process using port 8000
lsof -i :8000
fuser 8000/tcp

# Kill process
kill -9 <PID>

# Or change port in .env
```

### 2. MongoDB Connection Failed

```bash
# Check MongoDB status
sudo systemctl status mongod

# Start MongoDB
sudo systemctl start mongod

# Check MongoDB connectivity
mongo --eval "db.adminCommand('ping')"

# View MongoDB logs
tail -f /var/log/mongodb/mongod.log
```

### 3. Nginx Configuration Issues

```bash
# Test configuration
sudo nginx -t

# View Nginx errors
tail -f /var/log/nginx/error.log

# Reload Nginx
sudo systemctl reload nginx
```

### 4. Environment Variables Not Loaded

```bash
# Verify PM2 has env vars
pm2 show ldu-backend

# Manually specify env file
pm2 start app.js --env-file .env.production

# Check actual environment
pm2 exec "printenv" ldu-backend
```

### 5. SSL Certificate Issues

```bash
# Check certificate expiration
openssl x509 -in /etc/letsencrypt/live/your-domain.com/fullchain.pem -text -noout

# Renew certificate
sudo certbot renew --dry-run

# Test SSL
curl -I https://your-domain.com
```

### 6. Out of Memory

```bash
# Check memory usage
free -h
ps aux --sort=-%mem | head

# Increase PM2 memory limit
pm2 start app.js --max-memory-restart 500M

# MongoDB memory
# Edit /etc/mongod.conf for storage.wiredTiger.engineConfig.cacheSizeGB
```

### 7. Application Not Starting

```bash
# View detailed PM2 logs
pm2 logs ldu-backend --lines 100 --err

# View system logs
journalctl -xe

# Run manually to see errors
cd /opt/ldu-system/backend
source venv/bin/activate
python -m uvicorn server:app --reload
```

---

## Post-Deployment Checklist

- [ ] MongoDB is running and accessible
- [ ] Backend .env.production configured with strong JWT_SECRET
- [ ] Frontend .env.production configured with correct REACT_APP_BACKEND_URL
- [ ] SSL certificate installed and auto-renewal configured
- [ ] Nginx reverse proxy is configured and working
- [ ] Both applications are running (PM2/Docker/Systemd)
- [ ] Health checks passing
- [ ] Can login with admin account
- [ ] Can access frontend from domain
- [ ] Logs are being collected properly
- [ ] Firewall rules allow necessary ports (80, 443)
- [ ] Database backups scheduled
- [ ] Monitoring/alerting configured
- [ ] Team has access to logs and monitoring dashboard

---

## Performance Optimization

### Backend (Python/FastAPI)
```python
# In server.py, increase workers for production
# python -m uvicorn server:app --workers 4
```

### Frontend (React/Node)
```bash
# Use production build
npm run build

# Serve with compression
npm install -g serve
serve -s build -l 3000
```

### Database (MongoDB)
```bash
# Enable indexing on frequently queried fields
# Create indexes for better query performance
# Monitor with: mongostat
```

### Nginx
```nginx
# Caching
proxy_cache_valid 200 30m;

# Connection pooling
upstream backend {
    keepalive 32;
}
```

---

## Security Best Practices

1. **Change Default Credentials**
   - ADMIN_EMAIL and ADMIN_PASSWORD
   - MongoDB root password

2. **Secure Environment Variables**
   - Use strong JWT_SECRET (40+ random characters)
   - Never commit .env files to git
   - Restrict file permissions: `chmod 600 .env.production`

3. **Firewall Configuration**
   ```bash
   sudo ufw allow 22/tcp    # SSH
   sudo ufw allow 80/tcp    # HTTP
   sudo ufw allow 443/tcp   # HTTPS
   sudo ufw deny 8000/tcp   # Block backend direct access
   sudo ufw deny 3000/tcp   # Block frontend direct access
   ```

4. **MongoDB Security**
   - Enable authentication
   - Run on localhost only (not exposed to internet)
   - Use connection string with credentials

5. **Nginx Security Headers** (already in nginx.conf)
   - HSTS
   - X-Frame-Options
   - X-Content-Type-Options
   - CSP

---

## Getting Help

- Check logs: `pm2 logs` or `docker compose logs`
- View status: `pm2 status` or `docker compose ps`
- Verify connectivity: `curl http://localhost:8000/api/auth/me`
- Check system resources: `top`, `free -h`, `df -h`

For persistent issues, contact your system administrator with:
- Relevant log excerpts
- Environment configuration (sanitized)
- System specifications
- Steps to reproduce the issue
