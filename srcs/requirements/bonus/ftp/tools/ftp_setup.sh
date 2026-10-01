#!/bin/bash
set -e

if [ -n "$FTP_PASSWORD_FILE" ] && [ -f "$FTP_PASSWORD_FILE" ]; then
    FTP_PASS=$(cat "$FTP_PASSWORD_FILE")
else
    FTP_PASS="${FTP_PASSWORD:-ftp_secret_pass}"
fi

FTP_USER="${FTP_USER:-ftpuser}"

mkdir -p /var/run/vsftpd/empty /var/www/html

if ! id -u "$FTP_USER" >/dev/null 2>&1; then
    echo "[FTP] Creating user '$FTP_USER'..."
    useradd -m -d /var/www/html -s /bin/bash "$FTP_USER" || true
    echo "${FTP_USER}:${FTP_PASS}" | chpasswd
    usermod -aG www-data "$FTP_USER" || true
else
    echo "${FTP_USER}:${FTP_PASS}" | chpasswd
fi

chown -R www-data:www-data /var/www/html
chmod -R 775 /var/www/html

echo "[FTP] Starting vsftpd in foreground..."
exec /usr/sbin/vsftpd /etc/vsftpd.conf
