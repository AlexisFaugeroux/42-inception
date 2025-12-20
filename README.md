_This project has been created as part of the 42 curriculum by afaugero._

# Inception

A Docker-based infrastructure project that sets up a complete LEMP stack (Linux, Nginx, MariaDB, PHP) with WordPress and multiple bonus services, all running in isolated containers.

## Description

Inception is a system administration project that demonstrates containerization concepts using Docker. The goal is to set up a small infrastructure composed of different services running in dedicated containers, orchestrated via Docker Compose.

### Core Services

| Service       | Description                                                          |
| ------------- | -------------------------------------------------------------------- |
| **Nginx**     | Web server with TLS termination (HTTPS only) acting as reverse proxy |
| **MariaDB**   | Relational database server for WordPress data persistence            |
| **WordPress** | PHP-FPM application with automatic installation and Redis caching    |

### Bonus Services

| Service      | Description                                                |
| ------------ | ---------------------------------------------------------- |
| **Redis**    | In-memory cache backend for WordPress object caching       |
| **FTP**      | vsftpd server providing file access to WordPress directory |
| **Adminer**  | Web-based database management interface                    |
| **Resume**   | Static portfolio website with interactive navigation       |
| **cAdvisor** | Real-time container monitoring and metrics                 |

## Instructions

### Prerequisites

- Docker and Docker Compose installed
- Make utility
- Port 443 available (HTTPS)
- Domain name configured in `/etc/hosts` (e.g., `127.0.0.1 afaugero.42.fr`)

### Installation

1. Clone the repository:

```bash
git clone <repository-url>
cd inception
```

2. Configure environment variables in `srcs/.env`:

```bash
# Domain
DOMAIN_NAME=afaugero.42.fr

# Database credentials
DB_NAME=wordpress-database
DB_USER=wordpress-user
DB_PASSWORD=<your-secure-password>
DB_ROOT_PASSWORD=<your-secure-root-password>

# WordPress configuration
WP_ADMIN_USER=<admin-username>
WP_ADMIN_PASSWORD=<admin-password>
WP_ADMIN_EMAIL=<admin-email>

# Redis
REDIS_PASSWORD=<redis-password>
```

3. Build and start all services:

```bash
make up_build
```

### Available Commands

| Command         | Description                                         |
| --------------- | --------------------------------------------------- |
| `make up`       | Start all containers                                |
| `make up_build` | Build and start all containers                      |
| `make down`     | Stop containers (preserves volumes)                 |
| `make nuke`     | Destroy everything: containers, volumes, and images |
| `make re`       | Complete rebuild (nuke + up_build)                  |

### Access Points

All web services are accessed through Nginx reverse proxy on port 443 (HTTPS):

| URL                          | Service             |
| ---------------------------- | ------------------- |
| `https://<domain>/`          | WordPress site      |
| `https://<domain>/adminer`   | Database management |
| `https://<domain>/resume/`   | Portfolio website   |
| `https://<domain>/cadvisor/` | Container monitoring |

FTP is the only service with direct port exposure (required by the FTP protocol):
- Port 21: FTP control connection
- Ports 4000-4005: FTP passive data transfer

## Project Description

### Docker Architecture

This project uses Docker to create an isolated, reproducible infrastructure. Each service runs in its own container built from Alpine or Debian base images, connected through a custom bridge network named `inception`.

**Port exposure strategy**: Only Nginx (443) and FTP (21, 4000-4005) expose ports to the host. All other services communicate internally and are accessed through Nginx reverse proxy.

```
                          ┌─────────────────────────────────────────┐
                          │            Docker Network               │
                          │              "inception"                │
     HTTPS:443            │                                         │
    (exposed)             │  ┌─────────┐      ┌──────────┐         │
         │                │  │  Redis  │◄─────│WordPress │         │
         ▼                │  │  :6379  │      │  :9000   │         │
    ┌─────────┐           │  │(internal)│      │(internal)│         │
    │  Nginx  │───────────┼──┤         │      │          │         │
    │  :443   │           │  └─────────┘      └────┬─────┘         │
    └────┬────┘           │                        │               │
         │                │  ┌─────────┐           │               │
         ├──/adminer──────┼──│ Adminer │           ▼               │
         │                │  │  :8080  │      ┌──────────┐         │
         ├──/cadvisor/────┼──│(internal)│      │ MariaDB  │         │
         │                │  └─────────┘      │  :3306   │         │
         │                │  ┌─────────┐      │(internal)│         │
         └──/resume/──────┼──│ Resume  │      └──────────┘         │
                          │  │   :80   │                           │
                          │  │(internal)│      ┌──────────┐         │
                          │  └─────────┘      │   FTP    │         │
                          │  ┌─────────┐      │:21,4000+ │         │
                          │  │cAdvisor │      │(exposed) │         │
                          │  │  :8080  │      └──────────┘         │
                          │  │(internal)│                           │
                          │  └─────────┘                           │
                          └─────────────────────────────────────────┘
```

### Design Choices

- **Alpine Linux** as base image for most services (minimal footprint ~5MB)
- **TLS 1.2/1.3 only** for secure HTTPS connections
- **Named volumes** for persistent data (MariaDB, WordPress)
- **Non-root users** inside containers for security
- **Health checks** and dependency ordering between services
- **Redis caching** for improved WordPress performance

---

### Virtual Machines vs Docker

| Aspect             | Virtual Machines                             | Docker Containers                               |
| ------------------ | -------------------------------------------- | ----------------------------------------------- |
| **Isolation**      | Full hardware virtualization with hypervisor | Process-level isolation using kernel namespaces |
| **Resource Usage** | Heavy - includes full OS (GB of RAM/disk)    | Lightweight - shares host kernel (MB of RAM)    |
| **Startup Time**   | Minutes to boot full OS                      | Seconds to start container                      |
| **Portability**    | VM images are large and hypervisor-dependent | Container images are small and portable         |
| **Use Case**       | Running different OS, strong isolation needs | Microservices, consistent environments, CI/CD   |

**This project uses Docker** because:

- Services are lightweight and don't require full OS isolation
- Fast iteration during development (quick rebuilds)
- Easy orchestration with Docker Compose
- Consistent environment across development and production

---

### Secrets vs Environment Variables

| Aspect         | Environment Variables                | Docker Secrets                                      |
| -------------- | ------------------------------------ | --------------------------------------------------- |
| **Storage**    | Stored in container environment      | Stored encrypted in Docker swarm                    |
| **Visibility** | Visible via `docker inspect`         | Only accessible inside container at `/run/secrets/` |
| **Scope**      | Available to all processes           | Mounted as files, explicit access                   |
| **Security**   | Less secure - can leak in logs/debug | More secure - encrypted at rest and in transit      |
| **Complexity** | Simple, works everywhere             | Requires Docker Swarm mode                          |

**This project uses environment variables** because:

- Simpler setup without requiring Swarm mode
- Adequate for development/learning environment
- `.env` files are gitignored to prevent credential leaks
- Production deployments should migrate to Docker Secrets or external vaults

---

### Docker Network vs Host Network

| Aspect                | Docker Bridge Network                 | Host Network                              |
| --------------------- | ------------------------------------- | ----------------------------------------- |
| **Isolation**         | Containers isolated from host network | Container shares host's network namespace |
| **Port Mapping**      | Explicit port publishing required     | No mapping needed, direct port access     |
| **Service Discovery** | Built-in DNS by container name        | Must use localhost/127.0.0.1              |
| **Security**          | Better isolation, controlled exposure | Less isolation, all ports exposed         |
| **Performance**       | Slight overhead from NAT              | Native network performance                |

**This project uses a custom bridge network** because:

- Service discovery via container names (e.g., `mariadb`, `redis`)
- Network isolation - only exposed ports are accessible
- Clear separation between services
- Containers can communicate without exposing ports to host

---

### Docker Volumes vs Bind Mounts

| Aspect          | Docker Volumes                                       | Bind Mounts                             |
| --------------- | ---------------------------------------------------- | --------------------------------------- |
| **Management**  | Docker manages location (`/var/lib/docker/volumes/`) | You specify exact host path             |
| **Portability** | More portable, abstracted from host                  | Tied to host filesystem structure       |
| **Backup**      | Easy with `docker volume` commands                   | Manual file system operations           |
| **Performance** | Optimized for containers                             | Depends on host filesystem              |
| **Use Case**    | Persistent data (databases, uploads)                 | Development (live code reload), configs |

**This project uses both:**

- **Named volumes** for MariaDB and WordPress data (persistence, managed by Docker)
- **Bind mounts** for SSL certificates and Resume website (direct file access during development)

## Resources

### Documentation

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/)
- [WordPress Developer Resources](https://developer.wordpress.org/)
- [WP-CLI Handbook](https://make.wordpress.org/cli/handbook/)

### Tutorials

- [Docker for Beginners](https://docker-curriculum.com/)
- [Alpine Linux Wiki](https://wiki.alpinelinux.org/)
- [vsftpd Configuration](https://security.appspot.com/vsftpd.html)

### AI Usage

AI assistance (Claude) was used during this project for:

- **Troubleshooting**: Debugging container networking and service communication issues
- **Best practices**: Reviewing Dockerfile configurations and security considerations
- **Comparisons**: Articulating the differences between Docker concepts (volumes, networks, secrets)

All code implementation, configuration files, and architectural decisions were made by the student, with AI serving as a reference tool similar to documentation and tutorials.
