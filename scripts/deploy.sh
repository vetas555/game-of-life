#!/bin/bash
# Deploy script for Conway's Game of Life on Ubuntu VM with nginx
set -e

VM_NAME="docker-vm"
SITE_DIR="/var/www/game-of-life"
CONFIG_NAME="game-of-life"
HOST_IP="192.168.64.3"

echo "=== Game of Life Deployment ==="

# Detect if running inside VM or on host
if [ -f /etc/multipass_vm ]; then
    echo "Running inside VM..."
    INSIDE_VM=1
else
    echo "Running on host, targeting VM: $VM_NAME"
    INSIDE_VM=0
fi

install_nginx() {
    echo "[1/6] Installing nginx..."
    if [ "$INSIDE_VM" -eq 1 ]; then
        sudo apt-get update -qq
        sudo apt-get install -y -qq nginx
    else
        multipass exec "$VM_NAME" -- bash -c "sudo apt-get update -qq && sudo apt-get install -y -qq nginx"
    fi
}

prepare_site() {
    echo "[2/6] Preparing site directory..."
    if [ "$INSIDE_VM" -eq 1 ]; then
        sudo mkdir -p "$SITE_DIR"
        sudo chown www-data:www-data "$SITE_DIR"
        sudo chmod 755 "$SITE_DIR"
    else
        multipass exec "$VM_NAME" -- bash -c "sudo mkdir -p $SITE_DIR && sudo chown www-data:www-data $SITE_DIR && sudo chmod 755 $SITE_DIR"
    fi
}

copy_files() {
    echo "[3/6] Copying application files..."
    if [ "$INSIDE_VM" -eq 1 ]; then
        sudo cp /tmp/index.html "$SITE_DIR/index.html"
        sudo chown www-data:www-data "$SITE_DIR/index.html"
        sudo chmod 644 "$SITE_DIR/index.html"
    else
        multipass transfer "$(dirname "$0")/../index.html" "$VM_NAME:/tmp/index.html"
        multipass exec "$VM_NAME" -- bash -c "sudo cp /tmp/index.html $SITE_DIR/index.html && sudo chown www-data:www-data $SITE_DIR/index.html && sudo chmod 644 $SITE_DIR/index.html"
    fi
}

configure_nginx() {
    echo "[4/6] Configuring nginx..."
    CONFIG_CONTENT="server {
    listen 80 default_server;
    listen [::]:80 default_server;
    root $SITE_DIR;
    index index.html;
    server_name _;
    location / {
        try_files \$uri \$uri/ =404;
    }
}"

    if [ "$INSIDE_VM" -eq 1 ]; then
        echo "$CONFIG_CONTENT" | sudo tee "/etc/nginx/sites-available/$CONFIG_NAME" > /dev/null
        sudo rm -f "/etc/nginx/sites-enabled/default"
        sudo ln -sf "/etc/nginx/sites-available/$CONFIG_NAME" "/etc/nginx/sites-enabled/$CONFIG_NAME"
    else
        echo "$CONFIG_CONTENT" > /tmp/nginx-config
        multipass transfer /tmp/nginx-config "$VM_NAME:/tmp/nginx-config"
        multipass exec "$VM_NAME" -- bash -c "sudo cp /tmp/nginx-config /etc/nginx/sites-available/$CONFIG_NAME && sudo rm -f /etc/nginx/sites-enabled/default && sudo ln -sf /etc/nginx/sites-available/$CONFIG_NAME /etc/nginx/sites-enabled/$CONFIG_NAME"
    fi
}

start_nginx() {
    echo "[5/6] Starting and enabling nginx..."
    if [ "$INSIDE_VM" -eq 1 ]; then
        sudo nginx -t
        sudo systemctl restart nginx
        sudo systemctl enable nginx
    else
        multipass exec "$VM_NAME" -- bash -c "sudo nginx -t && sudo systemctl restart nginx && sudo systemctl enable nginx"
    fi
}

verify() {
    echo "[6/6] Verifying deployment..."
    if [ "$INSIDE_VM" -eq 1 ]; then
        curl -s -o /dev/null -w "%{http_code}" http://localhost/
    else
        HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "http://$HOST_IP/")
        if [ "$HTTP_CODE" = "200" ]; then
            echo "SUCCESS: App is accessible at http://$HOST_IP/"
        else
            echo "ERROR: HTTP $HTTP_CODE"
            exit 1
        fi
    fi
}

install_nginx
prepare_site
copy_files
configure_nginx
start_nginx
verify

echo "=== Deployment Complete ==="
