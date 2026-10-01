#!/bin/bash
set -e

mkdir -p /var/www/adminer

if [ ! -f /var/www/adminer/index.php ]; then
    echo "[Adminer] Downloading Adminer..."
    curl -sSLo /var/www/adminer/index.php https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php
fi

echo "[Adminer] Starting Adminer standalone server on 0.0.0.0:8080..."
exec php -S 0.0.0.0:8080 -t /var/www/adminer
