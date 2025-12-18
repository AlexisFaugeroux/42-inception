FROM alpine:3.22

RUN apk update && \
    apk add --no-cache \
    vsftpd \
    && rm -rf /var/cache/apk* \
    && mkdir -p /var/run/vsftpd/empty

COPY ./tools/init.sh /usr/local/bin/init.sh

RUN chmod +x /usr/local/bin/init.sh

ENTRYPOINT ["/usr/local/bin/init.sh"]
