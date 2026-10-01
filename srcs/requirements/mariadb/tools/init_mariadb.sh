#!/bin/bash
set -e

# Read passwords from Docker secret files or environment variables
if [ -n "$MYSQL_PASSWORD_FILE" ] && [ -f "$MYSQL_PASSWORD_FILE" ]; then
    DB_PASS=$(cat "$MYSQL_PASSWORD_FILE")
else
    DB_PASS="${MYSQL_PASSWORD:-inception_pass}"
fi

if [ -n "$MYSQL_ROOT_PASSWORD_FILE" ] && [ -f "$MYSQL_ROOT_PASSWORD_FILE" ]; then
    DB_ROOT_PASS=$(cat "$MYSQL_ROOT_PASSWORD_FILE")
else
    DB_ROOT_PASS="${MYSQL_ROOT_PASSWORD:-root_secret_pass}"
fi

# Ensure mysqld directories exist with proper permissions
mkdir -p /run/mysqld /var/lib/mysql /var/log/mysql
chown -R mysql:mysql /run/mysqld /var/lib/mysql /var/log/mysql

# Initialize database system tables if not already present
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "[MariaDB] Initializing database system tables..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql --skip-test-db > /dev/null
fi

# Configure database, root user and application user if application database doesn't exist
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    echo "[MariaDB] Creating initial database and users via bootstrap..."
    mysqld --user=mysql --bootstrap << EOF
USE mysql;
FLUSH PRIVILEGES;

-- Secure root user
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASS}';

-- Create database
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

-- Create application user with remote access
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';

FLUSH PRIVILEGES;
EOF
    echo "[MariaDB] Database '${MYSQL_DATABASE}' and user '${MYSQL_USER}' created successfully."
else
    echo "[MariaDB] Existing database directory detected. Skipping database creation."
fi

echo "[MariaDB] Starting MariaDB server..."
exec mysqld --user=mysql --console
