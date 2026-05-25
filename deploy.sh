#!/usr/bin/env bash
set -euo pipefail

# deploy.sh - Deploy crud-app-php on Ubuntu (interactive)
# Usage: sudo ./deploy.sh [REPO_URL]

REPO_URL=${1:-}
TARGET_DIR=${2:-/var/www/crud-app-php}
NGINX_SRC_CONF=$(pwd)/nginx.site.conf
NGINX_DEST_CONF=/etc/nginx/sites-available/crud-app-php.conf

if [[ $EUID -ne 0 ]]; then
  echo "This script must be run as root (use sudo)."
  exit 1
fi

if [[ -z "$REPO_URL" ]]; then
  read -rp "Repository URL (git clone): " REPO_URL
fi

echo "Updating apt and installing packages..."
apt update
apt install -y git nginx php-fpm php-mysql unzip curl mariadb-server

echo "Cloning repository into $TARGET_DIR..."
if [[ -d "$TARGET_DIR/.git" ]]; then
  echo "Repository already exists in $TARGET_DIR, pulling latest changes..."
  git -C "$TARGET_DIR" pull
else
  git clone "$REPO_URL" "$TARGET_DIR"
fi

echo "Setting ownership and permissions..."
mkdir -p "$TARGET_DIR/uploads"
chown -R www-data:www-data "$TARGET_DIR"
chmod -R 750 "$TARGET_DIR/uploads"

if [[ -f "$NGINX_SRC_CONF" ]]; then
  echo "Copying Nginx site config..."
  cp "$NGINX_SRC_CONF" "$NGINX_DEST_CONF"
  ln -sf "$NGINX_DEST_CONF" /etc/nginx/sites-enabled/crud-app-php.conf
else
  echo "Warning: $NGINX_SRC_CONF not found in repo. Please provide an Nginx config." >&2
fi

echo "Testing nginx configuration and reloading..."
nginx -t
systemctl reload nginx

echo "Enabling and starting php-fpm and mariadb..."
systemctl enable --now php*-fpm || true
systemctl enable --now mariadb || true

if [[ -f "$TARGET_DIR/setup.sh" ]]; then
  read -rp "Run repository setup.sh? (y/N): " RUN_SETUP
  if [[ "$RUN_SETUP" =~ ^[Yy]$ ]]; then
    chmod +x "$TARGET_DIR/setup.sh"
    (cd "$TARGET_DIR" && sudo ./setup.sh)
  fi
fi

echo "Deployment finished. Check logs if something failed."
echo " - Nginx error log: /var/log/nginx/crud-app-error.log"
echo " - Nginx access log: /var/log/nginx/crud-app-access.log"
