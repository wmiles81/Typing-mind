# TypingMind Synology NAS Deployment Checklist

Use this checklist to ensure you've completed all necessary steps for deploying TypingMind on your Synology NAS with the GMLNAS.com domain.

## Pre-Deployment Checklist

### System Requirements
- [ ] Synology NAS running DSM 7.0 or higher
- [ ] SSH access enabled (Control Panel > Terminal & SNMP > Enable SSH)
- [ ] Admin access to DSM Control Panel
- [ ] At least 1GB free storage space
- [ ] Stable internet connection

### Domain and Network
- [ ] Domain name registered (GMLNAS.com)
- [ ] DNS A record configured to point to NAS public IP
- [ ] Router port forwarding configured (ports 80 and 443)
- [ ] (Optional) DDNS configured if using dynamic IP

### Software Prerequisites

**For Docker Deployment:**
- [ ] Docker or Container Manager installed from Package Center

**For Node.js Deployment:**
- [ ] Node.js v18+ installed from Package Center
- [ ] (Optional) PM2 installed globally

---

## Deployment Checklist

### 1. Initial Setup
- [ ] SSH into Synology NAS
- [ ] Navigate to appropriate directory (`/volume1/docker/typingmind` or `/volume1/web`)
- [ ] Clone TypingMind repository
- [ ] Verify files are present (`ls` command)

### 2. Application Deployment

**Docker Method:**
- [ ] Dockerfile is present
- [ ] Docker image built successfully
- [ ] Container is running (`docker ps` shows typingmind)
- [ ] Container set to auto-restart (`--restart always`)
- [ ] Application accessible on `http://localhost:3000`

**Node.js Method:**
- [ ] Dependencies installed (`npm install` completed)
- [ ] PM2 installed and configured
- [ ] Application started with PM2
- [ ] PM2 configured for auto-start on boot
- [ ] Application accessible on `http://localhost:3000`

### 3. SSL Certificate
- [ ] Let's Encrypt certificate requested
- [ ] Certificate issued successfully for GMLNAS.com
- [ ] Certificate shows as valid in DSM (Control Panel > Security > Certificate)
- [ ] Certificate set as default for GMLNAS.com

### 4. Reverse Proxy Configuration
- [ ] Reverse proxy rule created
- [ ] Source: HTTPS, GMLNAS.com, port 443
- [ ] Destination: HTTP, localhost, port 3000
- [ ] HSTS enabled
- [ ] HTTP/2 enabled
- [ ] WebSocket enabled (Custom Header tab)
- [ ] Rule saved and active

### 5. Firewall Configuration
- [ ] Firewall checked (if enabled)
- [ ] Port 80 allowed (for Let's Encrypt renewal)
- [ ] Port 443 allowed (for HTTPS access)
- [ ] No conflicts with other services

### 6. Network Configuration
- [ ] Router port forwarding verified
  - [ ] External port 80 → NAS IP:80
  - [ ] External port 443 → NAS IP:443
- [ ] DNS records propagated (test with `nslookup GMLNAS.com`)
- [ ] Can access NAS from external network

---

## Post-Deployment Testing

### Local Access
- [ ] Application loads at `http://[NAS-IP]:3000`
- [ ] No console errors in browser
- [ ] Interface displays correctly

### Domain Access (Internal Network)
- [ ] Application loads at `https://GMLNAS.com`
- [ ] SSL certificate is valid (no browser warnings)
- [ ] No mixed content warnings
- [ ] All features work (camera, microphone permissions available)

### External Access
- [ ] Application loads from outside network at `https://GMLNAS.com`
- [ ] SSL certificate is valid
- [ ] No connection errors
- [ ] Performance is acceptable

### Feature Testing
- [ ] Can create a new chat
- [ ] Can enter and save API keys
- [ ] Local storage working (data persists after refresh)
- [ ] Can upload files (if using GPT-4 Vision)
- [ ] Voice input works (requires HTTPS)
- [ ] Text-to-speech works (requires HTTPS)

---

## Configuration Checklist

### TypingMind Setup
- [ ] Accessed TypingMind at `https://GMLNAS.com`
- [ ] License key entered (if applicable)
- [ ] OpenAI API key configured
- [ ] (Optional) Claude API key configured
- [ ] (Optional) Gemini API key configured
- [ ] (Optional) Other custom models configured

### Security Best Practices
- [ ] SSL/HTTPS is enforced
- [ ] Firewall rules are minimal and necessary
- [ ] SSH port changed from default (recommended)
- [ ] Strong admin password set
- [ ] 2FA enabled for DSM (recommended)
- [ ] Regular backups configured

---

## Maintenance Checklist

### Regular Maintenance
- [ ] Update script (`update.sh`) tested and working
- [ ] Backup strategy in place
- [ ] Update schedule established (monthly recommended)
- [ ] Logs monitored regularly
- [ ] SSL certificate auto-renewal verified

### Monitoring
- [ ] Application status checked
  - Docker: `docker ps | grep typingmind`
  - PM2: `pm2 status`
- [ ] Logs reviewed for errors
  - Docker: `docker logs typingmind`
  - PM2: `pm2 logs typingmind`
- [ ] SSL certificate expiration monitored
- [ ] Disk space monitored

---

## Troubleshooting Checklist

If something isn't working, check:

- [ ] Service is running (docker ps / pm2 status)
- [ ] Port 3000 is listening (`netstat -tulpn | grep 3000`)
- [ ] Reverse proxy configuration is correct
- [ ] SSL certificate is valid and not expired
- [ ] DNS records are correct (`nslookup GMLNAS.com`)
- [ ] Port forwarding is configured on router
- [ ] Firewall allows traffic on ports 80 and 443
- [ ] Application logs for errors
- [ ] Browser console for JavaScript errors
- [ ] Using HTTPS (not HTTP) for domain access

---

## Documentation Reference

- [ ] Read `SYNOLOGY_SETUP.md` for detailed instructions
- [ ] Read `QUICK_START.md` for quick reference
- [ ] Bookmarked TypingMind documentation: https://docs.typingmind.com
- [ ] Know where to get support: support@typingmind.com

---

## Completion

- [ ] All checklist items completed
- [ ] TypingMind accessible at `https://GMLNAS.com`
- [ ] All features working as expected
- [ ] Deployment documented for future reference
- [ ] Team members notified (if applicable)

---

**Deployment Date:** _____________

**Deployed By:** _____________

**Notes:**

---

Congratulations! Your TypingMind installation on Synology NAS is complete! 🎉
