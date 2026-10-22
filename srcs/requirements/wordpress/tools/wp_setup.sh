#!/bin/bash
set -e

# Read passwords from Docker secret files or environment variables
if [ -n "$MYSQL_PASSWORD_FILE" ] && [ -f "$MYSQL_PASSWORD_FILE" ]; then
    DB_PASS=$(cat "$MYSQL_PASSWORD_FILE")
else
    DB_PASS="${MYSQL_PASSWORD:-inception_pass}"
fi

if [ -n "$WP_ADMIN_PASSWORD_FILE" ] && [ -f "$WP_ADMIN_PASSWORD_FILE" ]; then
    WP_ADMIN_PASS=$(cat "$WP_ADMIN_PASSWORD_FILE")
else
    WP_ADMIN_PASS="${WP_ADMIN_PASSWORD:-admin_secret_42}"
fi

if [ -n "$WP_USER_PASSWORD_FILE" ] && [ -f "$WP_USER_PASSWORD_FILE" ]; then
    WP_USER_PASS=$(cat "$WP_USER_PASSWORD_FILE")
else
    WP_USER_PASS="${WP_USER_PASSWORD:-user_secret_42}"
fi

mkdir -p /run/php /var/www/html

echo "[WordPress] Waiting for MariaDB to be available..."
until mysqladmin ping -h mariadb -u "${MYSQL_USER}" --password="${DB_PASS}" --silent; do
    echo "[WordPress] MariaDB is unavailable - sleeping 2s..."
    sleep 2
done
echo "[WordPress] Connected to MariaDB successfully."

cd /var/www/html

if [ ! -f "wp-config.php" ]; then
    echo "[WordPress] Downloading WordPress..."
    wp core download --allow-root --path=/var/www/html

    echo "[WordPress] Creating wp-config.php..."
    wp config create \
        --allow-root \
        --path=/var/www/html \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${DB_PASS}" \
        --dbhost="${MYSQL_HOST:-mariadb:3306}"

    echo "[WordPress] Installing WordPress core..."
    wp core install \
        --allow-root \
        --path=/var/www/html \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE:-Inception}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASS}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email

    echo "[WordPress] Creating regular user '${WP_USER}'..."
    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --role="${WP_USER_ROLE:-author}" \
        --user_pass="${WP_USER_PASS}" \
        --allow-root \
        --path=/var/www/html

    # Redis Object Cache Configuration (Bonus)
    echo "[WordPress] Configuring Redis Cache (bonus)..."
    wp config set WP_REDIS_HOST "${REDIS_HOST:-redis}" --allow-root --path=/var/www/html
    wp config set WP_REDIS_PORT "${REDIS_PORT:-6379}" --raw --allow-root --path=/var/www/html
    wp config set WP_CACHE true --raw --allow-root --path=/var/www/html
    wp plugin install redis-cache --activate --allow-root --path=/var/www/html || true
    wp redis enable --allow-root --path=/var/www/html || true

    echo "[WordPress] WordPress installation completed!"
else
    echo "[WordPress] WordPress is already configured."
    # Ensure Redis object cache is enabled if container restarted
    wp redis enable --allow-root --path=/var/www/html 2>/dev/null || true
fi

chown -R www-data:www-data /var/www/html

echo "[WordPress] Starting php-fpm8.2 in foreground..."
exec php-fpm8.2 -F
