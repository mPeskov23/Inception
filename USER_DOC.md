# Inception — User Documentation (USER_DOC)

This guide provides end users and administrators with simple, clear instructions on managing and using the **Inception** infrastructure stack.

---

## 1. Services Provided by the Stack

The stack delivers a complete, secure web publishing environment composed of the following services:

| Service | Protocol / Port | Purpose |
| :--- | :--- | :--- |
| **NGINX Gateway** | HTTPS (443) | Secure entrypoint with TLS 1.2 / TLS 1.3 encryption. |
| **WordPress + PHP-FPM** | Internal (9000) | Content Management System for blogs, pages, and media. |
| **MariaDB** | Internal (3306) | Relational database holding site articles, metadata, and user accounts. |
| **Redis Cache** | Internal (6379) | In-memory cache speeding up WordPress database queries. |
| **FTP Server (vsftpd)** | FTP (21, 40000-40005) | Direct file upload and download access to WordPress theme and media files. |
| **Adminer** | HTTPS (443 / `/adminer`) | Web-based interface for database inspection and maintenance. |
| **Static Showcase** | HTTPS (443 / `/static/`) | Non-PHP static portfolio showcase application. |
| **cAdvisor** | HTTPS (443 / `/cadvisor/`) | Google container telemetry dashboard monitoring CPU, memory, and disk usage. |

---

## 2. Starting and Stopping the Project

All management actions are executed from the root directory of the project using `make`:

### Starting the Project
To initialize data directories, compile custom images, and launch all services:
```bash
make
# or
make up
```

### Stopping the Project
To stop all active services cleanly without deleting your data:
```bash
make down
```

### Temporarily Pausing and Resuming
```bash
make stop     # Pause containers
make start    # Resume paused containers
make restart  # Restart all containers
```

---

## 3. Accessing the Website and Administration Panels

Ensure that `127.0.0.1 mpeskov.42.fr` is configured in `/etc/hosts` on your browser host machine.

### Web Interfaces
- **WordPress Website**:  
  Open your web browser and navigate to:  
  `https://mpeskov.42.fr`  
  *(Accept the self-signed SSL security warning during initial visit).*

- **WordPress Administration Dashboard**:  
  Navigate to:  
  `https://mpeskov.42.fr/wp-login.php` or `https://mpeskov.42.fr/wp-admin`

- **Database GUI (Adminer)**:  
  Navigate to:  
  `https://mpeskov.42.fr/adminer`  
  - **System**: `MySQL`
  - **Server**: `mariadb:3306`
  - **Username**: `inception_user` (or `root`)
  - **Password**: *(See section 4 below)*
  - **Database**: `inception_db`

- **Static Portfolio Showcase**:  
  Navigate to:  
  `https://mpeskov.42.fr/static/`

- **cAdvisor Metrics Dashboard**:  
  Navigate to:  
  `https://mpeskov.42.fr/cadvisor/`

---

## 4. Locating and Managing Credentials

Sensitive passwords and credentials are kept in the `./secrets/` directory on the host machine. These files are never committed to version control:

| Secret File | Description | Default Role / Username |
| :--- | :--- | :--- |
| `secrets/wp_admin_password.txt` | WordPress administrator password | `mpeskov_master` |
| `secrets/wp_user_password.txt` | WordPress standard author password | `regular_peer` |
| `secrets/db_password.txt` | MariaDB application user password | `inception_user` |
| `secrets/db_root_password.txt` | MariaDB root administrator password | `root` |
| `secrets/ftp_password.txt` | FTP user password | `ftpuser` |
| `secrets/credentials.txt` | Human-readable credentials overview | — |

### Connecting via FTP:
You can connect to the WordPress files using any standard FTP client or terminal:
```bash
ftp mpeskov.42.fr 21
# User: ftpuser
# Password: <content of secrets/ftp_password.txt>
```

### Changing a Password:
1. Update the respective `.txt` file in `./secrets/`.
2. Apply changes by recreating the containers:
   ```bash
   make re
   ```

---

## 5. Checking Service Health and Logs

### View Container Status
To check if all 8 services are running:
```bash
make status
```
All containers should display a status of `Up` (healthy).

### View Real-Time Logs
To follow live logs across all containers:
```bash
make logs
```
To view logs for an individual service:
```bash
docker compose -f srcs/docker-compose.yml logs -f nginx
docker compose -f srcs/docker-compose.yml logs -f wordpress
docker compose -f srcs/docker-compose.yml logs -f mariadb
```
