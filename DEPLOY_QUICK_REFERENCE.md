# LDU System - Quick Deployment Reference Card

## 🚀 Choose Your Deployment Method

### Option A: PM2 (Recommended for Single Server)
```bash
# Quick deploy script
bash deploy.sh              # Linux/macOS
deploy.bat                  # Windows

# OR Manual steps
cd /opt/ldu-system
pm2 start ecosystem.config.js --env production
pm2 save
```

### Option B: Docker (Recommended for Modern Stack)
```bash
cd /opt/ldu-system
docker compose up -d
docker compose logs -f
```

### Option C: Systemd (Linux Only)
```bash
sudo systemctl start ldu-backend.service
sudo systemctl start ldu-frontend.service
sudo systemctl status ldu-backend.service
```

---

## ⚙️ Pre-Deployment Checklist

**Before running deploy script:**

1. **Set Passwords**
   ```bash
   # Edit backend/.env.production
   JWT_SECRET=<generate strong random string>
   ADMIN_PASSWORD=<set strong password>
   ```

2. **Update Domain**
   ```bash
   # Edit both .env.production files
   FRONTEND_URL=https://your-domain.com
   REACT_APP_BACKEND_URL=https://your-domain.com/api
   ```

3. **Update MongoDB URL (if remote)**
   ```bash
   MONGO_URL=mongodb://user:pass@remote-server:27017
   ```

4. **Ensure MongoDB is Running**
   ```bash
   sudo systemctl start mongod
   ```

---

## 📋 Configuration Files

| File | Purpose | When to Edit |
|------|---------|--------------|
| `backend/.env.production` | Backend secrets | Before first deploy |
| `frontend/.env.production` | Frontend config | Before first deploy |
| `nginx.conf` | Reverse proxy | If using Nginx |
| `ecosystem.config.js` | PM2 config | If using PM2 |
| `docker-compose.yml` | Docker config | If using Docker |

---

## 🔐 Security Setup

### 1. Generate JWT Secret
```bash
# Linux/macOS
openssl rand -hex 32

# Windows (PowerShell)
-join (1..32 | ForEach-Object {[byte]::MinValue..[byte]::MaxValue | Get-Random | ForEach-Object {'{0:x2}' -f $_}}) | select -f 64
```

### 2. Generate Strong Password
Use a password manager or:
```bash
openssl rand -base64 32
```

### 3. Setup SSL Certificate
```bash
sudo certbot certonly --nginx -d your-domain.com
```

---

## 🔄 Common Deployment Tasks

### View Application Status
```bash
pm2 status                    # If using PM2
docker compose ps             # If using Docker
sudo systemctl status ldu-*   # If using Systemd
```

### View Logs
```bash
pm2 logs                      # If using PM2
docker compose logs -f        # If using Docker
journalctl -u ldu-backend -f  # If using Systemd
```

### Restart Applications
```bash
pm2 restart all               # If using PM2
docker compose restart        # If using Docker
sudo systemctl restart ldu-*  # If using Systemd
```

### Stop Applications
```bash
pm2 stop all                  # If using PM2
docker compose stop           # If using Docker
sudo systemctl stop ldu-*     # If using Systemd
```

---

## 🧪 Post-Deployment Verification

```bash
# Test backend health
curl https://your-domain.com/api/auth/me

# Test frontend accessibility
curl https://your-domain.com

# Check MongoDB
mongo --eval "db.adminCommand('ping')"

# Verify SSL certificate
openssl s_client -connect your-domain.com:443

# Monitor processes
pm2 monit                     # If using PM2
docker stats                  # If using Docker
top                          # System processes
```

---

## 📊 Monitoring Commands

```bash
# CPU and Memory usage
top -b -n 1 | head -20
free -h

# Disk space
df -h

# Network connections
ss -tuln
netstat -tuln

# Process details
ps aux | grep -E 'node|python'

# Port listening
lsof -i :8000
lsof -i :3000
```

---

## 🔧 Troubleshooting

| Issue | Solution |
|-------|----------|
| **Port in use** | `lsof -i :8000` then kill -9 PID |
| **MongoDB won't connect** | `sudo systemctl start mongod` |
| **Permission denied** | `sudo chown -R $USER:$USER /opt/ldu-system` |
| **Nginx 502 error** | Check if backend is running: `curl localhost:8000` |
| **SSL certificate error** | Verify cert exists: `ls -la /etc/letsencrypt/live/` |
| **Out of memory** | Check with `free -h` and increase swap or server size |
| **Env vars not loaded** | Restart service: `systemctl restart ldu-backend` |

---

## 🔄 Update Deployment

```bash
# Pull latest code
cd /opt/ldu-system
git pull origin main

# Rebuild frontend
cd frontend && npm install && npm run build

# Reinstall backend deps
cd ../backend && pip install -r requirements.txt

# Restart applications
pm2 restart all               # If using PM2
docker compose up -d --build  # If using Docker
sudo systemctl restart ldu-*  # If using Systemd
```

---

## 📱 Access URLs

After deployment, access your application at:
- **Frontend**: https://your-domain.com
- **Backend API**: https://your-domain.com/api
- **Backend Direct**: https://your-domain.com:8000 (if exposed)

---

## 🔑 Default Credentials (CHANGE AFTER LOGIN!)

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@yourdomain.com | <from .env.production> |
| Supervisor | supervisor@example.com | super123 |
| User | user@example.com | user123 |

---

## 📚 Full Documentation

- **Setup Guide**: See `SETUP.md`
- **Detailed Deployment**: See `DEPLOYMENT.md`
- **Changes Made**: See `CHANGES_SUMMARY.md`

---

## 🆘 Emergency Commands

```bash
# Force stop everything
pkill -9 node
pkill -9 python

# Hard restart
sudo systemctl restart nginx
sudo reboot

# Clear logs (careful!)
pm2 flush

# Full reset (careful!)
pm2 kill
```

---

**Last Updated**: 2026-04-21
**Maintained by**: Your Team
