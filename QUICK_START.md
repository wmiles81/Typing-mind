# Quick Start Guide for Synology NAS

## Option 1: Docker (Easiest - Recommended)

### Prerequisites
- Docker or Container Manager installed on Synology NAS
- SSH access to your NAS

### Steps

1. **SSH into your NAS:**
   ```bash
   ssh admin@GMLNAS.com
   ```

2. **Clone the repository:**
   ```bash
   mkdir -p /volume1/docker/typingmind
   cd /volume1/docker/typingmind
   git clone https://github.com/TypingMind/typingmind.git .
   ```

3. **Start with Docker Compose:**
   ```bash
   docker-compose up -d
   ```

   **OR build and run manually:**
   ```bash
   docker build -t typingmind:latest .
   docker run -d --name typingmind --restart always -p 3000:3000 typingmind:latest
   ```

4. **Verify it's running:**
   ```bash
   docker ps | grep typingmind
   curl http://localhost:3000
   ```

5. **Configure Reverse Proxy in DSM** (see SYNOLOGY_SETUP.md for details)
   - Control Panel > Login Portal > Advanced > Reverse Proxy
   - Create rule: HTTPS GMLNAS.com:443 → HTTP localhost:3000

6. **Access your installation:**
   - Open browser: `https://GMLNAS.com`

---

## Option 2: Node.js with PM2

### Prerequisites
- Node.js v18+ installed on Synology NAS
- SSH access to your NAS

### Steps

1. **SSH into your NAS:**
   ```bash
   ssh admin@GMLNAS.com
   ```

2. **Clone the repository:**
   ```bash
   cd /volume1/web
   git clone https://github.com/TypingMind/typingmind.git
   cd typingmind
   ```

3. **Install dependencies:**
   ```bash
   npm install
   ```

4. **Install PM2 globally:**
   ```bash
   sudo npm install -g pm2
   ```

5. **Create logs directory:**
   ```bash
   mkdir -p logs
   ```

6. **Start with PM2:**
   ```bash
   pm2 start ecosystem.config.js
   pm2 save
   pm2 startup
   ```

   Follow the instructions from `pm2 startup` command.

7. **Verify it's running:**
   ```bash
   pm2 status
   curl http://localhost:3000
   ```

8. **Configure Reverse Proxy in DSM** (see SYNOLOGY_SETUP.md for details)

9. **Access your installation:**
   - Open browser: `https://GMLNAS.com`

---

## Option 3: Simple Test (No persistence)

For quick testing only:

```bash
cd /volume1/web
git clone https://github.com/TypingMind/typingmind.git
cd typingmind
npm install
npm start
```

Then access at `http://[NAS-IP]:3000`

**Note:** This won't persist after closing SSH session. Use PM2 or Docker for production.

---

## Updating TypingMind

### Docker:
```bash
cd /volume1/docker/typingmind
git pull
docker-compose down
docker-compose up -d --build
```

### PM2:
```bash
cd /volume1/web/typingmind
git pull
pm2 restart typingmind
```

---

## Common Commands

### Docker
```bash
# View logs
docker logs -f typingmind

# Restart
docker restart typingmind

# Stop
docker stop typingmind

# Remove
docker rm typingmind
```

### PM2
```bash
# View logs
pm2 logs typingmind

# Restart
pm2 restart typingmind

# Stop
pm2 stop typingmind

# Monitor
pm2 monit
```

---

## Troubleshooting

If you encounter issues:

1. **Check if service is running:**
   ```bash
   # Docker
   docker ps

   # PM2
   pm2 status
   ```

2. **Check logs:**
   ```bash
   # Docker
   docker logs typingmind

   # PM2
   pm2 logs typingmind
   ```

3. **Test local access:**
   ```bash
   curl http://localhost:3000
   ```

4. **Verify port 3000 is listening:**
   ```bash
   netstat -tulpn | grep 3000
   ```

For detailed troubleshooting, see `SYNOLOGY_SETUP.md`.

---

## Next Steps

After successful deployment:

1. Obtain SSL certificate via Let's Encrypt in DSM
2. Configure reverse proxy for HTTPS
3. Access TypingMind at `https://GMLNAS.com`
4. Enter your TypingMind license key
5. Add your AI provider API keys
6. Start chatting!

For complete instructions, refer to `SYNOLOGY_SETUP.md`.
