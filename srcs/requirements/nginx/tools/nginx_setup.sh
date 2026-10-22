#!/bin/bash
set -e

mkdir -p /etc/nginx/ssl

# Generate self-signed TLS certificate if missing
if [ ! -f /etc/nginx/ssl/inception.crt ] || [ ! -f /etc/nginx/ssl/inception.key ]; then
    echo "[NGINX] Generating TLS certificate for domain ${DOMAIN_NAME:-mpeskov.42.fr}..."
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=FR/ST=Paris/L=Paris/O=42School/OU=Inception/CN=${DOMAIN_NAME:-mpeskov.42.fr}"
    chmod 600 /etc/nginx/ssl/inception.key
    chmod 644 /etc/nginx/ssl/inception.crt
fi

# Substitute DOMAIN_NAME in template
envsubst '${DOMAIN_NAME}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

echo "[NGINX] Starting NGINX in foreground on port 443 (TLSv1.2 / TLSv1.3)..."
exec nginx -g "daemon off;"
