#!/bin/bash
# Setup script to run inside docker-vm via Hermes subagent
set -e

echo "=== Hermes VM Subagent: Nginx Setup for Game of Life ==="

# 1. Install nginx
echo "[1/5] Installing nginx..."
sudo apt-get update -qq
sudo apt-get install -y -qq nginx

# 2. Create site directory
echo "[2/5] Creating site directory..."
SITE_DIR="/var/www/game-of-life"
sudo mkdir -p "$SITE_DIR"
sudo chown www-data:www-data "$SITE_DIR"
sudo chmod 755 "$SITE_DIR"

# 3. Write nginx config
echo "[3/5] Writing nginx configuration..."
sudo tee /etc/nginx/sites-available/game-of-life > /dev/null <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    root /var/www/game-of-life;
    index index.html;
    server_name _;

    location / {
        try_files $uri $uri/ =404;
    }
}
EOF

# 4. Enable site, disable default
echo "[4/5] Enabling site configuration..."
sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf /etc/nginx/sites-available/game-of-life /etc/nginx/sites-enabled/game-of-life

# 5. Validate and start nginx
echo "[5/5] Starting nginx..."
sudo nginx -t
sudo systemctl restart nginx
sudo systemctl enable nginx

echo "=== Nginx setup complete ==="
echo "Status:"
sudo systemctl is-active nginx
sudo systemctl is-enabled nginx
echo "Config test:"
sudo nginx -t 2>&1
