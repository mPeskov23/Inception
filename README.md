*This project has been created as part of the 42 curriculum by mpeskov.*

# Inception — System Administration & Docker Infrastructure

## Description

The **Inception** project is an infrastructure design and system administration exercise in the 42 curriculum. The goal is to build a secure, modular, and containerized microservices infrastructure on a virtual machine using **Docker** and **Docker Compose**, adhering to strict architectural and security constraints.

Each service operates inside its own isolated container, built from custom Dockerfiles based on the penultimate stable version of Debian (`debian:bookworm`). Ready-made container images (such as pre-built WordPress or MariaDB images from DockerHub) are strictly prohibited, ensuring a deep understanding of container provisioning, daemon lifecycle management, and network orchestration.

### Architectural Stack

- **NGINX**: The single secure public gateway into the cluster via HTTPS port 443, enforcing TLSv1.2 or TLSv1.3 protocols.
- **WordPress + PHP-FPM**: Dynamic CMS engine running decoupled from NGINX, communicating over FastCGI (port 9000). Automated via WP-CLI with strict user privilege separation (an administrator whose username excludes "admin" variants, plus a regular author).
- **MariaDB**: Relational database storage engine configured without an embedded web server, accepting connections strictly over the internal container network (port 3306).
- **Redis Cache (Bonus)**: High-performance in-memory cache integrated with WordPress through the Redis Object Cache plugin to reduce database load.
- **FTP Server (Bonus)**: VSFTPD daemon configured with local chroot jail providing direct file management access to the WordPress content volume.
- **Adminer (Bonus)**: Lightweight, single-script database management interface securely proxied through NGINX.
- **Static Website (Bonus)**: Pure Node.js portfolio showcase (non-PHP) served behind NGINX.
- **cAdvisor (Bonus)**: Container telemetry and resource monitoring daemon by Google, exposing container metrics and health analytics.

---

### Architectural Comparisons

#### 1. Virtual Machines vs Docker Containers
- **Virtual Machines (VMs)**: Virtualize hardware through a hypervisor (Type 1 or Type 2). Each VM runs a full-fledged guest operating system with its own kernel, memory management, and system services. This provides absolute isolation and the ability to run disparate operating systems on one host, but imposes heavy memory, storage, and CPU overhead with slow boot times.
- **Docker Containers**: Virtualize at the operating system level, sharing the host Linux kernel while isolating processes through Linux kernel **cgroups** (resource limits) and **namespaces** (PID, NET, IPC, MNT, UTS). Containers are lightweight, consume only the resources needed by running processes, and start in sub-seconds. In this project, a personal VM serves as the boundary host, inside of which Docker orchestrates individual microservices.

#### 2. Secrets vs Environment Variables
- **Environment Variables**: Accessible globally to all child processes spawned inside the container. They can inadvertently leak through process inspection tools (`docker inspect`, `ps aux`), system crash logs, error dumps, and child process inheritance.
- **Docker Secrets**: In this project, confidential data (database passwords, admin credentials) is decoupled from environment definitions. Secrets are stored in separate files on the host, passed into containers via Docker Compose secrets mounts (in `/run/secrets/`), and made accessible only as read-only files with restricted permissions. They are never committed to version control and are excluded from container inspect dumps.

#### 3. Docker Network vs Host Network
- **Host Network (`network_mode: host`)**: Removes network isolation between the container and the host machine. The container shares the host’s network stack and IP address directly, potentially leading to port collisions and exposing internal management ports to the outside world.
- **Docker Bridge Network**: Creates a private software bridge. Containers communicate using secure internal DNS resolution (e.g., `mariadb`, `wordpress`), while only designated ports (e.g., port 443 for NGINX) are exposed to the external network. All inter-container communication remains shielded from the outside world.

#### 4. Docker Volumes vs Bind Mounts
- **Bind Mounts**: Mount an arbitrary existing directory from the host filesystem directly into the container. Their behavior is tightly coupled to host path structures and host file ownership/permissions, making them less portable.
- **Docker Named Volumes**: Managed directly by the Docker engine (`/var/lib/docker/volumes/...` or configured with explicit storage drivers). They decouple storage lifecycle from container lifecycles, safely persisting data across container rebuilds (`docker compose down && docker compose up`). In Inception, named volumes are explicitly configured with local bind drivers to persist database and website files inside `/home/<login>/data/` on the host machine.

---

## Instructions

### Prerequisites
- Operating System: Linux (Debian 11/12 or Ubuntu recommended) in a Virtual Machine.
- Required packages: `docker.io`, `docker-compose-plugin` (or `docker-compose`), `make`, `git`, `openssl`, `curl`.
- Host configuration: Add `127.0.0.1 mpeskov.42.fr` to `/etc/hosts`.

### Quick Start

1. **Clone the repository:**
   ```bash
   git clone <repository_url> Inception
   cd Inception
   ```

2. **Configure your environment:**
   Verify or customize configuration parameters in `srcs/.env` (or copy from `srcs/.env.example`).

3. **Build and launch the stack:**
   ```bash
   make
   ```
   This target:
   - Creates host storage folders: `/home/mpeskov/data/wordpress` and `/home/mpeskov/data/mariadb`.
   - Generates local secret files in `./secrets/` if absent.
   - Builds all custom Docker images without using `:latest`.
   - Starts all 8 microservices in detached mode.

4. **Verify running containers:**
   ```bash
   make status
   ```

5. **Stop or cleanup:**
   - Stop containers: `make down`
   - Full cleanup (removes images, volumes, and data): `make fclean`
   - Clean rebuild: `make re`

---

## Resources & AI Disclosure

### References
- [Docker Documentation: Get Started & Dockerfile best practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- [Docker Compose File Specification](https://docs.docker.com/compose/compose-file/)
- [NGINX Official Documentation: SSL/TLS Termination](https://nginx.org/en/docs/http/configuring_https_servers.html)
- [MariaDB Knowledge Base: mysqld Options & Bootstrap](https://mariadb.com/kb/en/)
- [WP-CLI Command Reference](https://make.wordpress.org/cli/commands/)
- [VSFTPD Official Documentation & Manpages](https://security.appspot.com/vsftpd/vsftpd_conf.html)
- [Google cAdvisor GitHub Repository](https://github.com/google/cadvisor)

### AI Usage Disclosure
In accordance with Chapter IV & VI of the 42 Inception subject:
- **AI Tool Used**: DeepMind Antigravity AI Assistant.
- **Tasks & Project Parts Assisted**:
  - Drafting initial boilerplate configurations and Dockerfile dependency manifests for Debian Bullseye.
  - Reviewing the subject requirements to ensure 100% compliance with evaluation rules (avoiding `latest`, avoiding infinite loops like `tail -f`, ensuring non-admin username constraints, and validating secret storage mechanisms).
  - Designing the static showcase responsive UI styling and generating the markdown documentation structure (`USER_DOC.md`, `DEV_DOC.md`, `SUBMISSION_GUIDE.md`).
- **Human Verification**: All generated code, scripts, configurations, and commands were reviewed, validated, and tested for correctness, safety, and adherence to 42 evaluation norms.
