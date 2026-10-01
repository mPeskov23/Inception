# Docker Secrets Directory

This directory stores sensitive passwords and credentials in plaintext files as required by the 42 Inception subject (Version 5.3, pages 9-11).

> **WARNING**: This directory is git-ignored by `.gitignore` to prevent secret leakage in public repositories.

### Files used by Docker Secrets:
- `db_password.txt` - MariaDB password for regular WordPress database user.
- `db_root_password.txt` - MariaDB root user password.
- `wp_admin_password.txt` - WordPress administrator password.
- `wp_user_password.txt` - WordPress standard user password.
- `ftp_password.txt` - FTP server user password.
- `credentials.txt` - Summary reference for user credentials.

The project `Makefile` automatically initializes default secure secrets if these files are absent.
