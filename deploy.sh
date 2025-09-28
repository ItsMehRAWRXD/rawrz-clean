#!/bin/bash

# RawrZ Clean - DigitalOcean Deployment Script
echo "🚀 RawrZ Clean Security Platform Deployment"
echo "==========================================="

sleep 2

# Step 1: Update System
echo "📦 Updating system packages..."
sudo apt update && sudo apt upgrade -y -qq

# Step 2: Install Node.js
echo "📦 Installing Node.js..."
if ! command -v node &> /dev/null; then
    curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    sudo apt-get install -y nodejs
fi

# Step 3: Install Dependencies
echo "📦 Installing dependencies..."
npm install --production

# Step 4: Setup Environment
if [ ! -f .env ]; then
    echo "⚙️ Generating secure environment..."
    echo "AUTH_TOKEN=$(openssl rand -hex 32)" > .env
    echo "JWT_SECRET=$(openssl rand -hex 32)" >> .env
    echo "PORT=8080" >> .env
    echo "NODE_ENV=production" >> .env
    echo "CORS_ORIGIN=*" >> .env
    echo "LOG_LEVEL=info" >> .env
fi

# Step 5: Setup Security
echo "🔒 Setting up secure user..."
sudo useradd -r -s /bin/false rawrz-clean 2>/dev/null || true
sudo mkdir -p /var/log/rawrz-clean 2>/dev/null || true

# Step 6: Firewall Rules
echo "🔥 Configuring firewall..."
sudo ufw allow 22/tcp      # SSH
sudo ufw allow 8081/tcp    # RawrZ Clean
sudo ufw --force enable 2>/dev/null || true

# Step 7: Create systemd service
echo "⚙️ Installing service..."
sudo tee /etc/systemd/system/rawrz-clean.service > /dev/null <<EOF
[Unit]
Description=RawrZ Clean Security Platform
After=network.target

[Service]
Type=simple
User=rawrz-clean
Group=rawrz-clean
WorkingDirectory=$(pwd)
ExecStart=/usr/bin/node rawrz-standalone.js
Restart=always
RestartSec=10

# Security settings
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ReadWritePaths=$(pwd)

[Install]
WantedBy=multi-user.target
EOF

# Step 8: Start Services
echo "🎯 Starting services..."
sudo systemctl daemon-reload
sudo systemctl enable rawrz-clean
sudo systemctl restart rawrz-clean

# Step 9: Verify installation
echo "✅ Installation Status:"
echo "====================="
sudo systemctl status rawrz-clean --no-pager -l 0 --lines=10

LOCAL_IP=$(hostname -I | awk '{print $1}')
EXTERNAL_IP=$(curl -s checkip.amazonaws.com 2>/dev/null || echo "external-ip-fetch-failed")

echo ""
echo "🌐 RawrZ Clean Security Platform Ready!"
echo "======================================"
echo "LOCAL:   http://$LOCAL_IP:8081"
echo "EXTERNAL: http://$EXTERNAL_IP:8081"
echo ""
echo "📡 Available Endpoints:"
echo "https://$EXTERNAL_IP:8081/panel      (Security Panel)"
echo "https://$EXTERNAL_IP:8081/encrypt    (Encryption Tools)"
echo "https://$EXTERNAL_IP:8081/health     (Health Check)"
echo ""
echo "🔑 Auth token is set in: .env"
echo ""

echo "✅ RawrZ Clean deployed successfully!"
