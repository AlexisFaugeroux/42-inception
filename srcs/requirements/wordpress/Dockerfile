FROM alpine:3.22

RUN apk update && \
    apk add --no-cache \
    wget \
    curl \
    php-fpm \
    php-mysqli \ # db connection \
    php-dom \ # handles dom \
    php-xml \ # handles xml \
    php-mbstring \ # handles multibytes string \
    php-gd \ # images handling \
    php-opcache \ # improves cache performances \
    php-curl \ # handles external communications (APIs, updates, plugins)
    php-zip \
    && rm -rf /var/cache/apk*

# Download wp-cli, useful for db configuration
RUN wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

COPY ./tools/init.sh ./usr/local/bin/init.sh
RUN chmod +x ./usr/local/bin/init.sh

EXPOSE 9000

ENTRYPOINT ["./usr/local/bin/init.sh"]
