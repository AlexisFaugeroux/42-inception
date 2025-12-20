# User Documentation

This guide explains how to use and manage the Inception infrastructure as an end user or administrator.

## Services Overview

The Inception stack provides the following services:

### Main Services

| Service | Purpose | Access |
|---------|---------|--------|
| **WordPress** | Content management system for creating and managing your website | `https://afaugero.42.fr/` |
| **MariaDB** | Database storing all WordPress content (posts, pages, users, settings) | Internal only |
| **Nginx** | Web server handling all HTTPS traffic and routing | Port 443 |

### Additional Services

| Service | Purpose | Access |
|---------|---------|--------|
| **Adminer** | Web interface to manage the database directly | `https://afaugero.42.fr/adminer` |
| **Redis** | Caching system that speeds up WordPress | Internal only |
| **FTP** | File transfer for uploading/downloading WordPress files | Port 21 |
| **Resume** | Portfolio/resume static website | `https://afaugero.42.fr/resume/` |
| **cAdvisor** | Monitoring dashboard showing container resource usage | `https://afaugero.42.fr/cadvisor/` |

## Starting and Stopping the Project

### Starting the Project

Open a terminal in the project root directory and run:

```bash
make up
```

To rebuild all containers before starting (recommended after configuration changes):

```bash
make up_build
```

Wait for all services to initialize. The first startup may take a few minutes as containers are built and WordPress is installed.

### Stopping the Project

To stop all services while preserving your data:

```bash
make down
```

To completely reset everything (removes all data, images, and volumes):

```bash
make nuke
```

> **Warning**: `make nuke` will delete all your WordPress content, database, and uploaded files permanently.

## Accessing the Website

### WordPress Site

1. Ensure the domain is configured in your hosts file:
   ```
   127.0.0.1 afaugero.42.fr
   ```

2. Open your browser and navigate to:
   ```
   https://afaugero.42.fr/
   ```

3. Accept the self-signed certificate warning (this is expected for local development).

### WordPress Admin Panel

1. Navigate to:
   ```
   https://afaugero.42.fr/wp-admin
   ```

2. Log in with the administrator credentials (see [Credentials](#credentials) section below).

3. From the admin panel you can:
   - Create and edit posts/pages
   - Manage users
   - Install themes and plugins
   - Configure site settings

### Database Administration (Adminer)

1. Navigate to:
   ```
   https://afaugero.42.fr/adminer
   ```

2. Enter the database connection details:
   - **System**: MySQL
   - **Server**: `mariadb` (this is the Docker container name, resolved via internal DNS)
   - **Username**: Value of `DB_USER` from `.env`
   - **Password**: Value of `DB_PASSWORD` from `.env`
   - **Database**: Value of `DB_NAME` from `.env`

### Container Monitoring (cAdvisor)

Access real-time container metrics at:
```
https://afaugero.42.fr/cadvisor/
```

This shows CPU, memory, network, and filesystem usage for all running containers.

### Verifying Redis Caching

To check that Redis is properly caching WordPress data:

```bash
# Check if Redis has cached keys
docker exec redis redis-cli -a <REDIS_PASSWORD> DBSIZE

# Monitor Redis activity in real-time (then browse the site)
docker exec redis redis-cli -a <REDIS_PASSWORD> MONITOR

# Check cache hit/miss statistics
docker exec redis redis-cli -a <REDIS_PASSWORD> INFO stats | grep keyspace
```

Replace `<REDIS_PASSWORD>` with the value from your `.env` file.

## Credentials

### Credential Locations

All credentials are stored in the environment file:
```
srcs/.env
```

### Default Credentials

| Service | Username Variable | Password Variable |
|---------|------------------|-------------------|
| WordPress Admin | `WP_ADMIN_USER` | `WP_ADMIN_PASSWORD` |
| WordPress Editor | `WP_USER_NAME` | `WP_USER_PASSWORD` |
| Database | `DB_USER` | `DB_PASSWORD` |
| Database Root | `root` | `DB_ROOT_PASSWORD` |
| Redis | N/A | `REDIS_PASSWORD` |
| FTP | `WP_ADMIN_USER` | `WP_ADMIN_PASSWORD` |

### Changing Credentials

1. Stop the project:
   ```bash
   make down
   ```

2. Edit the `.env` file:
   ```bash
   nano srcs/.env
   ```

3. For credential changes to take effect in the database, you may need to reset:
   ```bash
   make nuke
   make up_build
   ```

> **Note**: Changing database credentials after initial setup requires a full reset (`make nuke`) as the credentials are set during first initialization.

### Security Recommendations

- Change all default passwords before deploying
- Use strong, unique passwords for each service
- Never commit the `.env` file to version control
- Regularly backup your data before making changes

## Checking Service Status

### Quick Health Check

Run this command to see all running containers:

```bash
docker ps
```

All services should show `Up` status. Expected containers:
- `nginx`
- `wordpress`
- `mariadb`
- `redis`
- `ftp`
- `adminer`
- `resume`
- `cadvisor`

### Detailed Status Check

View logs for all services:
```bash
docker-compose -f srcs/docker-compose.yml logs
```

View logs for a specific service:
```bash
docker-compose -f srcs/docker-compose.yml logs wordpress
docker-compose -f srcs/docker-compose.yml logs mariadb
docker-compose -f srcs/docker-compose.yml logs nginx
```

### Verifying Each Service

| Service | How to Verify |
|---------|---------------|
| **Nginx** | Visit `https://afaugero.42.fr/` - should load WordPress |
| **WordPress** | Visit `https://afaugero.42.fr/wp-admin` - login page appears |
| **MariaDB** | Access via Adminer and run a query |
| **Redis** | Run `docker exec redis redis-cli -a <password> DBSIZE` - should return > 0 |
| **FTP** | Connect with an FTP client to port 21 |
| **Adminer** | Visit `https://afaugero.42.fr/adminer` - login page appears |
| **Resume** | Visit `https://afaugero.42.fr/resume/` - portfolio loads |
| **cAdvisor** | Visit `https://afaugero.42.fr/cadvisor/` - metrics dashboard appears |

### Common Issues

| Problem | Solution |
|---------|----------|
| Site not loading | Check if containers are running with `docker ps` |
| Certificate error | Expected for self-signed certs - proceed anyway |
| Database connection error | Ensure MariaDB container is fully started (check logs) |
| 502 Bad Gateway | WordPress container may still be initializing - wait and refresh |
| FTP connection refused | Check that ports 21 and 4000-4005 are not blocked |

## FTP Access

### Connecting via FTP

Use an FTP client (FileZilla, Cyberduck, etc.) with these settings:

| Setting | Value |
|---------|-------|
| Host | `afaugero.42.fr` or `localhost` |
| Port | `21` |
| Protocol | FTP (not SFTP) |
| Username | Value of `WP_ADMIN_USER` |
| Password | Value of `WP_ADMIN_PASSWORD` |
| Transfer Mode | Passive |

### FTP Directory Structure

Once connected, you'll have access to the WordPress directory:
```
/var/www/html/
├── wp-admin/
├── wp-content/
│   ├── themes/
│   ├── plugins/
│   └── uploads/
├── wp-includes/
└── wp-config.php
```

Use FTP to:
- Upload custom themes to `wp-content/themes/`
- Upload plugins to `wp-content/plugins/`
- Backup or restore uploaded media from `wp-content/uploads/`
