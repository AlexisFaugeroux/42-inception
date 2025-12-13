FROM alpine:3.22

RUN apk update  && \
    apk add --no-cache \
    redis \
    && rm -rf /var/cache/apk/*

COPY ./tools/redis.conf /usr/local/etc/redis/redis.conf
COPY ./tools/init.sh /usr/local/bin/init.sh
RUN chmod +x /usr/local/bin/init.sh

EXPOSE 6379

ENTRYPOINT ["usr/local/bin/init.sh"]
