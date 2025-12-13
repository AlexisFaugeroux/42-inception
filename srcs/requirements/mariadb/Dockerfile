FROM alpine:3.22

RUN apk update && \
    apk add --no-cache \
    mariadb \
    mariadb-client \
    && rm -rf /var/cache/apk/* \
    && sed -i '/skip-networking/d' /etc/my.cnf.d/mariadb-server.cnf

ENV DB_DIR /var/lib/mysql

# Grant mariadb directory ownership to mysql user and group
# -R: apply to all sub-directories
RUN mkdir -p $DB_DIR && \
    chown -R mysql:mysql $DB_DIR && \
    mkdir -p /run/mysqld && \
    chown -R mysql:mysql /run/mysqld

COPY ./tools/init.sh /usr/local/bin/init.sh
RUN chmod +x /usr/local/bin/init.sh

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/init.sh"]
