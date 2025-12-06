FROM alpine:3.22

RUN apk update && \
    apk add --no-cache \
    mariadb \
    mariadb-client \
    && rm -rf /var/cache/apk/*

ENV DB_DIR

RUN mkdir -p $DB_DIR && \
    # Grant mariadb directory ownership to mysql user and group
    # -R: apply to all sub-directories
    chown -R mysql:mysql $DB_DIR && \
    chmod 777 /run/mysqld

COPY ./tools/init.sh /usr/local/bin/init.sh
RUN chmod +x /usr/local/bin/init.sh

EXPOSE 3306

ENTRYPOINT ["./usr/local/bin/init.sh"]
