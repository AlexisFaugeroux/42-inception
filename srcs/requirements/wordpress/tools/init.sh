#!/bin/sh

set -e

echo "--- Start wordpress install script ---"

# Check for required env vars
if [ -z "$WP_DB_NAME" ] || [ -z "$WP_DB_USER" ] || [ -z "$WP_DB_PASSWORD" ] || [ -z "$WP_ADMIN_USER" ] || [ -z "$WP_ADMIN_PASSWORD" ] || [ -z "$WP_ADMIN_EMAIL" ]; then
  echo "Error: required environment variables missing"
  exit 1
fi

# Wait for db to be reachable
echo "Testing database connection..."
# -h: specify db host
# -u: specify user
# -p: specify password
# --silent: does not print on stdout or stderr
WAIT_COUNT=0
while ! mysqladmin ping -h "mariadb" -u "$WP_DB_USER" -p"$WP_DB_PASSWORD" --silent; do
  WAIT_COUNT=$((WAIT_COUNT + 1))

  if [ "$WAIT_COUNT" -gt 30 ]; then
    echo "Database connection failed, retrying..."
    exit 1
  fi

  sleep 2
done
echo "Database connection successful!"

# Wordpress install and config
if [ ! -f /var/www/html/wp-config.php ]; then
  echo "Setting up Wordpress..."


  # Download Wordpress core
  wp core download --path=/var/www/html --allow-root

  # Create configuration
  wp config create \
    --path=/var/www/html \
    --dbname="$WP_DB_NAME" \
    --dbuser="$WP_DB_USER" \
    --dbpass="$WP_DB_PASSWORD" \
    --dbhost=mariadb \
    --dbprefix="$WP_TABLE_PREFIX" \
    --allow-root

  # Install wordpress site
  wp core install \
    --path=/var/www/html \
    --url="$WP_URL" \
    --title="$WP_TITLE" \
    --admin_user="$WP_ADMIN_USER" \
    --admin_password="$WP_ADMIN_PASSWORD" \
    --admin_email="$WP_ADMIN_EMAIL" \
    --allow-root

  # Create user with editor role
  wp user create \
    --path=/var/www/html \
    "$WP_USER_NAME" \
    "$WP_USER_EMAIL" \
    --role=editor \
    --user_pass="$WP_USER_PASSWORD" \
    --allow-root

  # Redis Object Cache plugin
  cd /var/www/html
  wp plugin install redis-cache --activate --allow-root

  wp config set WP_REDIS_HOST redis --allow-root 
  wp config set WP_REDIS_PORT 6379 --allow-root 
  wp config set WP_REDIS_DATABASE 0 --allow-root 
  wp config set WP_REDIS_TIMEOUT 1 --allow-root 
  wp config set WP_REDIS_READ_TIMEOUT 1 --allow-root 
  wp config set WP_REDIS_PASSWORD "$REDIS_PASSWORD" --allow-root 
  wp config set WP_CACHE true --raw --allow-root 

  wp redis enable  --allow-root

  # Set ownership to PHP-FPM user
  chown -R nobody:nobody /var/www/html

  echo "Wordpress install complete!"
else
  echo "Wordpress already configured."
fi

# PHP-FPM listens to localhost by default (inside the container itself)
# It must listen to external connexions, so it must be changed to 0.0.0.0:9000 to listen to all interfaces
# -i (in-place): update the file directly, instead of printing the result on stdout
# 's/pattern/replace'
# .../www.conf: PHP-FPM pool config file
sed -i 's/listen = 127.0.0.1:9000/listen = 0.0.0.0:9000/' /etc/php83/php-fpm.d/www.conf

# Lauch PHP-FPM in the foreground
# exec replaces the current shell process, making php-fpm the process with PID 1 (which can handle signals)
echo "Start wordpress service"
exec php-fpm83 -F
