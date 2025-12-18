FROM debian:bullseye

RUN apt-get update && \
    apt-get install -y vsftpd \
    && rm -rf /var/cache/apk* \
    && mkdir -p /var/run/vsftpd/empty

COPY ./tools/init.sh /usr/local/bin/init.sh

RUN chmod +x /usr/local/bin/init.sh

ENTRYPOINT ["/usr/local/bin/init.sh"]
