# TypingMind Deployment on Synology NAS

## Complete Setup Guide for GMLNAS.com

This guide provides step-by-step instructions for deploying TypingMind on a Synology NAS with the domain GMLNAS.com.

---

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Method 1: Docker Deployment (Recommended)](#method-1-docker-deployment-recommended)
3. [Method 2: Node.js Direct Deployment](#method-2-nodejs-direct-deployment)
4. [HTTPS Configuration with Reverse Proxy](#https-configuration-with-reverse-proxy)
5. [Domain Configuration](#domain-configuration)
6. [Updating TypingMind](#updating-typingmind)
7. [Troubleshooting](#troubleshooting)

---

## Prerequisites

- Synology NAS with DSM 7.0 or higher
- SSH access enabled on your NAS
- Domain name configured: GMLNAS.com
- Valid SSL certificate for GMLNAS.com (can be obtained via Let's Encrypt through DSM)
- Admin access to DSM Control Panel

---

## Method 1: Docker Deployment (Recommended)

Docker is the easiest and most reliable method for deploying TypingMind on Synology NAS.

### Step 1: Install Docker

1. Open **Package Center** in DSM
2. Search for "Docker" (or "Container Manager" in newer DSM versions)
3. Click **Install**
4. Wait for installation to complete

### Step 2: Create Dockerfile

SSH into your Synology NAS and create a directory for TypingMind:

```bash
mkdir -p /volume1/docker/typingmind
cd /volume1/docker/typingmind
```

Create a `Dockerfile`:

```dockerfile
FROM node:18-alpine

WORKDIR /app

# Install http-server globally
RUN npm install -g http-server

# Copy the repository
COPY . .

# Expose port 3000
EXPOSE 3000

# Start the server
CMD ["http-server", "./src/", "-p", "3000"]
```

### Step 3: Clone Repository

```bash
cd /volume1/docker/typingmind
git clone https://github.com/TypingMind/typingmind.git .
```

### Step 4: Build Docker Image

```bash
docker build -t typingmind:latest .
```

### Step 5: Run Docker Container

```bash
docker run -d \
  --name typingmind \
  --restart always \
  -p 3000:3000 \
  typingmind:latest
```

Verify it's running:
```bash
docker ps | grep typingmind
```

---

## Method 2: Node.js Direct Deployment

If you prefer not to use Docker, you can deploy directly with Node.js.

### Step 1: Install Node.js

1. Open **Package Center** in DSM
2. Search for "Node.js"
3. Install **Node.js v18** or higher

### Step 2: Clone Repository

SSH into your NAS and clone the repository:

```bash
# Navigate to a suitable directory (adjust path as needed)
cd /volume1/web
git clone https://github.com/TypingMind/typingmind.git
cd typingmind
```

### Step 3: Install Dependencies

```bash
npm install
# or
yarn install
```

### Step 4: Run the Application

**Option A: Direct Run (Testing)**
```bash
npm run start
```

**Option B: Using PM2 (Recommended for Production)**

Install PM2 globally:
```bash
sudo npm install -g pm2
```

Create a PM2 ecosystem file:
```bash
cat > ecosystem.config.js << 'EOF'
module.exports = {
  apps: [{
    name: 'typingmind',
    script: 'npx',
    args: 'http-server ./src/ -p 3000',
    cwd: '/volume1/web/typingmind',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '500M',
    env: {
      NODE_ENV: 'production'
    }
  }]
};
EOF
```

Start with PM2:
```bash
pm2 start ecosystem.config.js
pm2 save
pm2 startup
```

Follow the instructions from `pm2 startup` to enable auto-start on boot.

---

## HTTPS Configuration with Reverse Proxy

TypingMind **requires HTTPS** when accessed from a domain (not localhost). Configure Synology's reverse proxy:

### Step 1: Obtain SSL Certificate

1. Go to **Control Panel > Security > Certificate**
2. Click **Add** > **Add a new certificate**
3. Select **Get a certificate from Let's Encrypt**
4. Enter:
   - Domain name: `GMLNAS.com` and `www.GMLNAS.com`
   - Email: your email address
5. Click **Apply**

### Step 2: Configure Reverse Proxy

1. Go to **Control Panel > Login Portal > Advanced > Reverse Proxy**
2. Click **Create**
3. Configure as follows:

**General Settings:**
- Description: `TypingMind`
- Source:
  - Protocol: `HTTPS`
  - Hostname: `GMLNAS.com`
  - Port: `443`
  - Enable HSTS: ✓ (checked)
  - Enable HTTP/2: ✓ (checked)

- Destination:
  - Protocol: `HTTP`
  - Hostname: `localhost`
  - Port: `3000`

4. Go to **Custom Header** tab and click **Create > WebSocket**
5. Click **Save**

### Step 3: Configure Firewall (if enabled)

1. Go to **Control Panel > Security > Firewall**
2. Ensure ports 80 and 443 are open for HTTPS traffic

---

## Domain Configuration

### On Your Domain Registrar:

Configure DNS A record to point to your NAS:

```
A    GMLNAS.com          →  [Your NAS Public IP]
A    www.GMLNAS.com      →  [Your NAS Public IP]
```

### Port Forwarding on Router:

If your NAS is behind a router, configure port forwarding:
- External Port 80 → NAS IP:80
- External Port 443 → NAS IP:443

### Dynamic DNS (Optional):

If you don't have a static IP:
1. Go to **Control Panel > External Access > DDNS**
2. Add a DDNS service
3. Update your domain's DNS to use the DDNS hostname

---

## Updating TypingMind

### For Docker Deployment:

```bash
cd /volume1/docker/typingmind
git pull
docker build -t typingmind:latest .
docker stop typingmind
docker rm typingmind
docker run -d \
  --name typingmind \
  --restart always \
  -p 3000:3000 \
  typingmind:latest
```

### For Node.js Deployment:

```bash
cd /volume1/web/typingmind
git pull
pm2 restart typingmind
```

---

## Troubleshooting

### Application Won't Start

Check logs:
```bash
# Docker
docker logs typingmind

# PM2
pm2 logs typingmind
```

### HTTPS Not Working

1. Verify SSL certificate is valid in **Control Panel > Security > Certificate**
2. Check reverse proxy configuration
3. Ensure ports 80 and 443 are accessible from outside

### Features Not Working (Camera, Microphone, etc.)

These features require HTTPS. Verify:
1. You're accessing via `https://GMLNAS.com` (not HTTP)
2. SSL certificate is valid and trusted
3. Browser has granted necessary permissions

### Cannot Access from Outside Network

1. Verify port forwarding is configured on your router
2. Check firewall settings on NAS
3. Verify DNS records are propagated: `nslookup GMLNAS.com`

### Application Running But Not Accessible

1. Verify the app is listening on port 3000:
   ```bash
   netstat -tulpn | grep 3000
   ```
2. Test locally first:
   ```bash
   curl http://localhost:3000
   ```
3. Check reverse proxy configuration

---

## Important Notes

1. **HTTPS is Mandatory**: TypingMind requires HTTPS for all features to work when accessed via a domain name.

2. **License Key Required**: You'll need a TypingMind license key to unlock all features. Enter it when you first access the application.

3. **API Keys**: You'll need API keys from OpenAI, Claude, or other AI providers to use the chat features.

4. **Data Storage**: All your data, chats, and API keys are stored locally in your browser's local storage. No data is sent to TypingMind servers except for license verification.

5. **Updates**: The self-hosted version updates are 1-2 versions behind the official typingmind.com website.

6. **Root Domain Only**: TypingMind must be deployed at the root domain (e.g., `https://GMLNAS.com/`), not in a subdirectory (e.g., `https://GMLNAS.com/typingmind/`).

---

## Next Steps

After deployment:

1. Access TypingMind at `https://GMLNAS.com`
2. Enter your license key (if you have one)
3. Configure your AI provider API keys
4. Start using TypingMind!

For more information, visit:
- Official Documentation: https://docs.typingmind.com
- GitHub Repository: https://github.com/TypingMind/typingmind
- Support: support@typingmind.com
