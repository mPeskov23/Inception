# Inception — Developer Documentation (DEV_DOC)

This technical reference outlines the architecture, configuration parameters, deployment lifecycles, and volume persistence mechanisms for developers maintaining or extending the **Inception** stack.

---

## 1. Environment Setup from Scratch

### Prerequisites
The stack is designed to run inside a virtual machine running a Debian-based Linux distribution (Debian 11/12 or Ubuntu 20.04/22.04 LTS).

Ensure system utilities and Docker engines are installed:
```bash
sudo apt-get update
sudo apt-get install -y git make curl openssl ca-certificates docker.io docker-compose-plugin
sudo usermod -aG docker $USER
newgrp docker
```

### Domain Name Configuration
Map the project domain to localhost in `/etc/hosts`:
```bash
echo "127.0.0.1 mpeskov.42.fr" | sudo tee -a /etc/hosts
```

### Configuration Files and Secrets Setup
The project structure separates configuration variables (`srcs/.env`) from sensitive secrets (`secrets/`):

1. **Environment File (`srcs/.env`)**:
   Contains non-secret system definitions (domain, database name, non-sensitive usernames). If missing, copy from template:
   ```bash
   cp srcs/.env.example srcs/.env
   ```
   Key variables in `srcs/.env`:
   - `LOGIN`: Learner username (`mpeskov`).
   - `DOMAIN_NAME`: Public virtual host (`mpeskov.42.fr`).
   - `DATA_PATH`: Base path for host persistence (`/home/mpeskov/data`).
   - `MYSQL_DATABASE`: MariaDB database name (`inception_db`).
   - `MYSQL_USER`: MariaDB non-root user (`inception_user`).
   - `WP_ADMIN_USER`: WordPress admin login (strictly non-admin, e.g. `mpeskov_master`).
   - `WP_USER`: Second WordPress user (`regular_peer`).

2. **Docker Secrets (`secrets/`)**:
   Docker Compose mounts plaintext files into `/run/secrets/` inside the respective containers:
   - `secrets/db_password.txt`
   - `secrets/db_root_password.txt`
   - `secrets/wp_admin_password.txt`
   - `secrets/wp_user_password.txt`
   - `secrets/ftp_password.txt`
   *Note: If these files do not exist, `make prepare` automatically populates them with default secure test passwords.*

---

## 2. Build and Launch Orchestration

The project build pipeline is driven by the root `Makefile` wrapping `docker compose`:

```bash
# Build and start all 8 services in the background
make

# Equivalent underlying Docker Compose command:
# docker compose -f srcs/docker-compose.yml up --build -d
```

### Execution Flow:
1. **Target `prepare`**: Creates directories `/home/mpeskov/data/wordpress` and `/home/mpeskov/data/mariadb`, checks `.env` and initializes `secrets/`.
2. **Target `build`**: Compiles all custom Dockerfiles located in `srcs/requirements/**` using `debian:bullseye` as the base image.
3. **Target `up`**:
   - Creates the private bridge network `inception`.
   - Initializes MariaDB, executing bootstrapping SQL routines to provision root credentials and database grants.
   - Launches WordPress, which polls MariaDB via `mysqladmin ping` until ready, downloads core files, installs WordPress with WP-CLI, creates two users, and attaches to Redis cache.
   - Boots NGINX with generated TLSv1.2/1.3 certificates, proxying FastCGI to WordPress and HTTP reverse-proxies to Adminer, Static Site, and cAdvisor.
   - Boots auxiliary bonus daemons: Redis, VSFTPD, Adminer, Static Site (Node.js), and cAdvisor.

---

## 3. Container and Volume Management Commands

### Daily Workflow Commands
```bash
# Inspect container health and port bindings
make status

# Follow consolidated logs
make logs

# Follow logs of a specific service
docker compose -f srcs/docker-compose.yml logs -f mariadb

# Execute an interactive shell inside a container
docker exec -it wordpress bash
docker exec -it mariadb bash
docker exec -it nginx bash

# Stop all containers without data loss
make down

# Restart the entire stack
make restart
```

### WP-CLI Debugging inside WordPress Container
```bash
docker exec -it wordpress wp user list --allow-root --path=/var/www/html
docker exec -it wordpress wp redis status --allow-root --path=/var/www/html
```

### Full Rebuild and Teardown
```bash
# Standard stop
make clean

# Complete purge (removes images, networks, volumes, and /home/<login>/data directory)
make fclean

# Complete fresh build and launch from clean state
make re
```

---

## 4. Data Storage and Persistence Architecture

Subject constraint: *"You must use Docker named volumes for these two persistent storages. Bind mounts are not allowed for these volumes. Both named volumes must store their data inside /home/login/data on the host machine."*

### Volume Architecture in `srcs/docker-compose.yml`:
We satisfy both requirements by defining **Docker Named Volumes** that utilize Docker's `local` driver with bind mount options:

```yaml
volumes:
  mariadb_data:
    name: mariadb_data
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /home/mpeskov/data/mariadb

  wordpress_data:
    name: wordpress_data
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /home/mpeskov/data/wordpress
```

### Host Persistence Verification:
- **WordPress Data**: Stored in `/home/mpeskov/data/wordpress`. Contains WordPress core files, `wp-config.php`, themes, plugins, and uploaded media.
- **MariaDB Data**: Stored in `/home/mpeskov/data/mariadb`. Contains InnoDB data files, schemas, and table records.

### Testing Persistence:
1. Start the stack: `make`
2. Create a test post in WordPress at `https://mpeskov.42.fr/wp-admin`.
3. Stop and destroy containers: `make down` (or `docker compose -f srcs/docker-compose.yml down`).
4. Re-launch the containers: `make up`.
5. Re-open `https://mpeskov.42.fr`: The test post, theme configurations, and database changes remain completely intact!
