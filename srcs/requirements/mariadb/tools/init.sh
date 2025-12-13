#!/bin/sh

set -e

echo "--- Start mariadb install script ---"

# Fix permissions on mounted volume
chown -R mysql:mysql "$DB_DIR"

# Check for required env vars
if [ -z "$MARIADB_DATABASE" ] || [ -z "$MARIADB_USER" ] || [ -z "$MARIADB_PASSWORD" ] || [ -z "$MARIADB_ROOT_PASSWORD" ]; then
  echo "Error: required environment variables are missing"
  exit 1
fi

if [ ! -d "$DB_DIR"/mysql ]; then
  # Create required system tables
  # --skip-test-db: does not intall default database named "test" for safety and optimization reasons
  mysql_install_db --user=mysql --datadir="$DB_DIR" --skip-test-db

  # Start mariadb temporarily in the background
  # --skip-networking: forces database not to listen to TCP/IP connexions
  # so that it starts safely as at this point no password has been set
  /usr/bin/mysqld --user=mysql --datadir="$DB_DIR" --skip-networking &

  # Wait for the database server to be ready
  WAIT_COUNT=0
  while ! mysqladmin ping -h "localhost" --silent; do
    WAIT_COUNT=$((WAIT_COUNT + 1))

    if [ "$WAIT_COUNT" -gt 30 ]; then
      echo "Error: mariadb server is not ready"
      exit 1
    fi

    sleep 2
  done
  echo "Temporary mariadb server ready"

  # Create user and wordpress database
  echo "Create user and wordpress database..."
  mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '$MARIADB_ROOT_PASSWORD';"
  mysql -u root -p"$MARIADB_ROOT_PASSWORD" <<EOF

    CREATE DATABASE IF NOT EXISTS \`$MARIADB_DATABASE\`;

    CREATE USER IF NOT EXISTS \`$MARIADB_USER\`@'%' IDENTIFIED BY '$MARIADB_PASSWORD';

    GRANT ALL PRIVILEGES ON \`$MARIADB_DATABASE\`.* TO \`$MARIADB_USER\`@'%';

    FLUSH PRIVILEGES;
EOF

  echo "Stopping temporary..."
  mysqladmin -u root -p"$MARIADB_ROOT_PASSWORD" shutdown

  echo "Database configuration complete!"
else
  echo "Database has been installed and configured, skipping..."
fi

# Launch MariaDB in the foreground
# exec replaces the current shell process, making mariadb the process with PID 1 (which can handle signals)
# --bind-address=0.0.0.0: listens to all container interfaces
echo "Start mariadb service"
exec /usr/bin/mysqld --user=mysql --datadir="$DB_DIR" --bind-address=0.0.0.0 --port=3306
