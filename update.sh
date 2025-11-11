#!/bin/bash

# TypingMind Update Script for Synology NAS
# This script helps you update your TypingMind installation

set -e

echo "=================================================="
echo "TypingMind Update Script"
echo "=================================================="
echo ""

# Detect deployment method
if [ -f "docker-compose.yml" ] && command -v docker-compose &> /dev/null; then
    DEPLOYMENT_METHOD="docker-compose"
elif command -v docker &> /dev/null && docker ps | grep -q typingmind; then
    DEPLOYMENT_METHOD="docker"
elif command -v pm2 &> /dev/null && pm2 list | grep -q typingmind; then
    DEPLOYMENT_METHOD="pm2"
else
    DEPLOYMENT_METHOD="unknown"
fi

echo "Detected deployment method: $DEPLOYMENT_METHOD"
echo ""

# Backup current version
echo "Creating backup..."
BACKUP_DIR="backups/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"
cp -r src "$BACKUP_DIR/"
echo "Backup created at: $BACKUP_DIR"
echo ""

# Pull latest changes
echo "Pulling latest changes from GitHub..."
git fetch origin
git pull origin main
echo "Latest changes pulled successfully!"
echo ""

# Update based on deployment method
case $DEPLOYMENT_METHOD in
    docker-compose)
        echo "Updating Docker Compose deployment..."
        docker-compose down
        docker-compose build --no-cache
        docker-compose up -d
        echo "Docker Compose deployment updated!"
        ;;

    docker)
        echo "Updating Docker deployment..."
        docker stop typingmind
        docker rm typingmind
        docker build -t typingmind:latest .
        docker run -d --name typingmind --restart always -p 3000:3000 typingmind:latest
        echo "Docker deployment updated!"
        ;;

    pm2)
        echo "Updating PM2 deployment..."
        pm2 restart typingmind
        echo "PM2 deployment updated!"
        ;;

    *)
        echo "Could not detect deployment method."
        echo "Please update manually according to your deployment method."
        echo "See SYNOLOGY_SETUP.md for instructions."
        exit 1
        ;;
esac

echo ""
echo "=================================================="
echo "Update completed successfully!"
echo "=================================================="
echo ""
echo "TypingMind has been updated to the latest version."
echo "Access your installation at: https://GMLNAS.com"
echo ""
