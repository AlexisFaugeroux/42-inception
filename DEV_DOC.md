# Developer Documentation

This guide explains how to set up, build, and maintain the Inception project as a developer.

## Environment Setup

### Prerequisites

Before starting, ensure you have the following installed:

| Requirement | Minimum Version | Check Command |
|-------------|-----------------|---------------|
| Docker | 20.10+ | `docker --version` |
| Docker Compose | 2.0+ | `docker-compose --version` |
| Make | Any | `make --version` |
| Git | Any | `git --version` |

### System Configuration

1. **Configure the domain in hosts file**

   Add the following line to `/etc/hosts`:
   ```
   127.0.0.1 afaugero.42.fr
   ```

   On macOS/Linux:
   ```bash
   sudo echo "127.0.0.1 afaugero.42.fr" >> /etc/hosts
   ```

2. **Ensure required ports are available**

   Only two services expose ports to the host:

   | Port | Service | Reason |
   |------|---------|--------|
   | 443 | Nginx (HTTPS) | Entry point for all web traffic |
   | 21 | FTP control | FTP protocol requirement |
   | 4000-4005 | FTP passive data | FTP passive mode transfers |

   All other services (WordPress, MariaDB, Redis, Adminer, cAdvisor, Resume) are internal only and accessed via Nginx reverse proxy.

   Check for conflicts:
   ```bash
   lsof -i :443
   lsof -i :21
   ```

### Configuration Files

#### Environment Variables (`srcs/.env`)

Create or edit the environment file with all required variables:

```bash
# Domain Configuration
DOMAIN_NAME=afaugero.42.fr
BUILD_PATH=./requirements

# Database Configuration
DB_NAME=wordpress-database
DB_USER=wordpress-user
DB_PASSWORD=<secure-password>
DB_ROOT_PASSWORD=<secure-root-password>

# WordPress Configuration
WP_DB_NAME=${DB_NAME}
WP_DB_USER=${DB_USER}
WP_DB_PASSWORD=${DB_PASSWORD}
WP_TABLE_PREFIX=wp_
WP_ADMIN_USER=<admin-username>
WP_ADMIN_PASSWORD=<admin-password>
WP_ADMIN_EMAIL=<admin-email>
WP_URL=https://${DOMAIN_NAME}
WP_TITLE=<site-title>
WP_USER_NAME=<editor-username>
WP_USER_PASSWORD=<editor-password>
WP_USER_EMAIL=<editor-email>

# Redis Configuration
REDIS_PASSWORD=<redis-password>
```

> **Important**: The `.env` file is gitignored. Never commit credentials to version control.

#### SSL Certificates

SSL certificates are auto-generated on first build and stored in:
```
srcs/requirements/nginx/certs/
```

To regenerate certificates:
```bash
rm -rf srcs/requirements/nginx/certs/*
make re
```

## Building and Launching

### Makefile Commands

| Command | Description | Use Case |
|---------|-------------|----------|
| `make up` | Start containers | Regular startup |
| `make up_build` | Build and start | After code changes |
| `make down` | Stop containers | Pause development |
| `make nuke` | Remove everything | Full reset |
| `make re` | Rebuild from scratch | Clean rebuild |

### Build Process

The build process follows this order:

```
make up_build
    │
    ├── docker-compose build
    │   ├── Build nginx image
    │   ├── Build mariadb image
    │   ├── Build wordpress image
    │   ├── Build redis image
    │   ├── Build ftp image
    │   ├── Build adminer image
    │   ├── Build resume image
    │   └── Build cadvisor image
    │
    └── docker-compose up -d
        └── Start all containers with dependencies
```

### Container Dependency Order

```
mariadb ─────┐
             ├──► wordpress ──► nginx (port 443 exposed)
redis ───────┘

adminer ──────────────────────► nginx (via /adminer proxy)
resume ───────────────────────► nginx (via /resume/ proxy)
cadvisor ─────────────────────► nginx (via /cadvisor/ proxy)
ftp ──────────────────────────► (standalone, ports 21 + 4000-4005 exposed)
```

### Internal Service Ports

These ports are only accessible within the Docker network:

| Service | Internal Port | Accessed Via |
|---------|---------------|--------------|
| WordPress | 9000 | Nginx FastCGI |
| MariaDB | 3306 | WordPress, Adminer |
| Redis | 6379 | WordPress |
| Adminer | 8080 | Nginx proxy `/adminer` |
| Resume | 80 | Nginx proxy `/resume/` |
| cAdvisor | 8080 | Nginx proxy `/cadvisor/` |

### First-Time Initialization

On first launch, the following occurs:

1. **MariaDB**: Creates database, users, and sets passwords
2. **WordPress**: Downloads core, creates `wp-config.php`, installs site
3. **Nginx**: Generates SSL certificates if not present
4. **Redis**: Starts with configured password

This process takes 1-2 minutes. Monitor with:
```bash
docker-compose -f srcs/docker-compose.yml logs -f
```

## Container Management

### Viewing Containers

```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# Container resource usage
docker stats
```

### Accessing Container Shells

```bash
# Access nginx container
docker exec -it nginx sh

# Access wordpress container
docker exec -it wordpress sh

# Access mariadb container
docker exec -it mariadb sh

# Access with bash (Debian-based containers)
docker exec -it adminer bash
```

### Viewing Logs

```bash
# All services
docker-compose -f srcs/docker-compose.yml logs

# Specific service
docker-compose -f srcs/docker-compose.yml logs wordpress

# Follow logs in real-time
docker-compose -f srcs/docker-compose.yml logs -f

# Last 100 lines
docker-compose -f srcs/docker-compose.yml logs --tail=100
```

### Restarting Services

```bash
# Restart a single service
docker-compose -f srcs/docker-compose.yml restart wordpress

# Restart all services
docker-compose -f srcs/docker-compose.yml restart
```

### Rebuilding a Single Service

```bash
# Rebuild and restart one service
docker-compose -f srcs/docker-compose.yml up -d --build wordpress
```

## Volume Management

### Volume Overview

| Volume Name | Type | Mount Point | Purpose |
|-------------|------|-------------|---------|
| `mariadb_data` | Named | `/var/lib/mysql` | Database files |
| `wordpress_data` | Named | `/var/www/html` | WordPress files |
| `nginx-certs` | Bind | `/etc/nginx/certs` | SSL certificates |
| `resume-data` | Bind | `/var/www/html` | Resume website |

### Listing Volumes

```bash
# List all Docker volumes
docker volume ls

# Inspect a specific volume
docker volume inspect mariadb_data
docker volume inspect wordpress_data
```

### Volume Locations

Named volumes are stored in Docker's managed directory:
```
/var/lib/docker/volumes/
├── mariadb_data/
│   └── _data/          # MySQL data files
└── wordpress_data/
    └── _data/          # WordPress files
```

Bind mounts reference project directories directly:
```
srcs/requirements/
├── nginx/certs/        # SSL certificates
└── resume/www/         # Resume website source
```

### Backing Up Data

```bash
# Backup WordPress files
docker run --rm -v wordpress_data:/data -v $(pwd):/backup \
  alpine tar czf /backup/wordpress-backup.tar.gz -C /data .

# Backup database
docker exec mariadb mysqldump -u root -p<password> \
  --all-databases > database-backup.sql
```

### Restoring Data

```bash
# Restore WordPress files
docker run --rm -v wordpress_data:/data -v $(pwd):/backup \
  alpine tar xzf /backup/wordpress-backup.tar.gz -C /data

# Restore database
docker exec -i mariadb mysql -u root -p<password> < database-backup.sql
```

### Clearing Volumes

```bash
# Remove specific volume (container must be stopped)
docker volume rm mariadb_data
docker volume rm wordpress_data

# Remove all unused volumes
docker volume prune

# Full cleanup (via Makefile)
make nuke
```

## Project Structure

```
inception/
├── Makefile                    # Build commands
├── README.md                   # Project overview
├── USER_DOC.md                 # User documentation
├── DEV_DOC.md                  # This file
└── srcs/
    ├── .env                    # Environment variables (gitignored)
    ├── docker-compose.yml      # Service definitions
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile
        │   ├── certs/          # SSL certificates (gitignored)
        │   └── tools/
        │       └── nginx.conf
        ├── mariadb/
        │   ├── Dockerfile
        │   └── tools/
        │       └── init.sh     # Database initialization
        ├── wordpress/
        │   ├── Dockerfile
        │   └── tools/
        │       └── init.sh     # WordPress installation
        ├── redis/
        │   ├── Dockerfile
        │   └── tools/
        │       └── redis.conf
        ├── ftp/
        │   ├── Dockerfile
        │   └── tools/
        │       └── init.sh
        ├── adminer/
        │   ├── Dockerfile
        │   └── tools/
        │       └── init.sh
        ├── resume/
        │   ├── Dockerfile
        │   └── www/            # Static website files
        └── cadvisor/
            └── Dockerfile
```

## Debugging

### Common Debug Commands

```bash
# Check container status
docker ps -a

# Inspect container configuration
docker inspect wordpress

# Check network connectivity
docker exec wordpress ping mariadb
docker exec wordpress ping redis

# Test database connection
docker exec wordpress wp db check --path=/var/www/html

# Check WordPress configuration
docker exec wordpress wp config list --path=/var/www/html
```

### Network Debugging

```bash
# List networks
docker network ls

# Inspect inception network
docker network inspect inception

# Check DNS resolution inside container
docker exec wordpress nslookup mariadb
```

### Log Locations Inside Containers

| Service | Log Location |
|---------|--------------|
| Nginx | `/var/log/nginx/error.log` |
| MariaDB | `docker logs mariadb` |
| PHP-FPM | `docker logs wordpress` |

### Redis Debugging

```bash
# Check Redis is running and responding
docker exec redis redis-cli -a <REDIS_PASSWORD> PING

# Check number of cached keys
docker exec redis redis-cli -a <REDIS_PASSWORD> DBSIZE

# List all cached keys
docker exec redis redis-cli -a <REDIS_PASSWORD> KEYS '*'

# Monitor Redis commands in real-time
docker exec redis redis-cli -a <REDIS_PASSWORD> MONITOR

# Check hit/miss statistics
docker exec redis redis-cli -a <REDIS_PASSWORD> INFO stats | grep keyspace

# Check WordPress Redis plugin status
docker exec wordpress wp redis status --path=/var/www/html --allow-root
```

## Development Workflow

### Making Changes

1. **Configuration changes** (Dockerfile, scripts):
   ```bash
   make up_build
   ```

2. **Environment variable changes**:
   ```bash
   make down
   # Edit srcs/.env
   make up
   ```

3. **Database schema changes**:
   ```bash
   make nuke
   make up_build
   ```

### Testing Changes

```bash
# Quick test cycle
make down && make up_build

# Full reset test
make re
```

### Adding a New Service

1. Create directory structure:
   ```bash
   mkdir -p srcs/requirements/newservice/tools
   ```

2. Create Dockerfile:
   ```dockerfile
   FROM alpine:3.22
   # ... configuration
   ```

3. Add to `docker-compose.yml`:
   ```yaml
   newservice:
     build:
       context: ${BUILD_PATH}/newservice
     # ... configuration
   ```

4. Rebuild:
   ```bash
   make up_build
   ```
