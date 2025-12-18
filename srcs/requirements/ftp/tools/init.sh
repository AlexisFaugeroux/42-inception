#!/bin/sh

set -e

if [ -z "$WP_UID" ] || [ -z "$WP_GID" ] || [ -z "$FTP_USERNAME" ] || [ -z "$FTP_USER_PASSWORD" ]; then
    echo "Missing required env vars"
    exit 1
fi

# Get the group name for the target GID
EXISTING_GROUP=$(getent group "$WP_GID" | cut -d: -f1)

if [ -n "$EXISTING_GROUP" ]; then
    FTP_GROUP="$EXISTING_GROUP"
else
    FTP_GROUP="ftp_group"
    addgroup -g $WP_GID "$FTP_GROUP"
fi

if ! id "$FTP_USERNAME" >/dev/null 2>&1; then
    # Check if UID is already taken
    if getent passwd "$WP_UID" >/dev/null 2>&1; then
        # UID taken, create user without specific UID, just add to group
	adduser -D -h /var/www/html -G "$FTP_GROUP" "$FTP_USERNAME" --gecos ""
    else
        # -D: do not ask for password
        # -h: define root repository for user
        # -u: assign user id to user
        # -G: assign user to group
        # --gecos: interactively ask for user info like real name, phone number..., "" bypass it
        adduser -D -h /var/www/html -u "$WP_UID" -G "$FTP_GROUP" "$FTP_USERNAME" --gecos ""
    fi
fi

echo "$FTP_USERNAME:$FTP_USER_PASSWORD" | chpasswd
echo "$FTP_USERNAME" >> /etc/vsftpd.userlist

chown -R "$WP_UID":"$WP_GID" /var/www/html

# vsftpd config
cat << EOF > /etc/vsftpd.conf
# General config
listen=YES
listen_ipv6=NO
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022
dirmessage_enable=YES
use_localtime=YES
xferlog_enable=YES
connect_from_port_20=YES

# Chroot security
chroot_local_user=YES
allow_writeable_chroot=YES
local_root=/var/www/html
secure_chroot_dir=/var/run/vsftpd/empty

# Ports config
pasv_enable=YES
pasv_min_port=${FTP_PORT_MIN:-4000}
pasv_max_port=${FTP_PORT_MAX:-4005}
pasv_address=${FTP_PUBLIC_ADDRESS:-127.0.0.1}

# Users config
userlist_enable=YES
userlist_deny=NO
userlist_file=/etc/vsftpd.userlist

# Required for Alpine, container compatibility
seccomp_sandbox=NO
background=NO
EOF

touch /var/log/vsftpd.log
chmod 644 /var/log/vsftpd.log

echo "FTP setup complete. Starting vsftpd on port 21..."

exec vsftpd /etc/vsftpd.conf
