#!/bin/sh

set -e

if [ -z "$WP_ADMIN_USER" ] || [ -z "$WP_ADMIN_PASSWORD" ]; then
    echo "Missing required env vars"
    exit 1
fi

# -b: define password in the command line
# -c: create file or erase it if already exists
htpasswd -b -c /etc/adminer/.htpasswd "$WP_ADMIN_USER" "$WP_ADMIN_PASSWORD"

cat <<EOF >> /etc/apache2/conf-available/adminer.conf
<Location /adminer>
 AuthType Basic
 AuthName "Restricted Resource"
 AuthBasicProvider file
 AuthUserFile /etc/adminer/.htpasswd
 Require valid-user
</Location>
EOF

# Activate additional conf and verify apache syntax
a2enconf adminer.conf
if [ apachectl configtest | grep "Syntax OK" | wc -l != 1 ]; then
    echo "Apache config test failed, exiting..."
    exit 1
fi

# Apply changes
systemctl restart apache2

exec php -S 0.0.0.0:5432 -t /var/www/html
