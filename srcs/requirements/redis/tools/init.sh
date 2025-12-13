#!/bin/sh

set -e

echo "--- Start redis install script ---"

#Inject password into config
if [ -n "$REDIS_PASSWORD" ]; then
    echo "requirepass $REDIS_PASSWORD" >> /usr/local/etc/redis/redis.conf
fi

echo "Start redis service"
exec redis-server /usr/local/etc/redis/redis.conf
