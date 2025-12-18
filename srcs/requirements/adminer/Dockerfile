FROM debian:bullseye

RUN apt update && \
    apt install -y php curl php-mysql \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/www/html \
    # -L: follow redirects
    # -o: output to file
    && curl -L https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php -o /var/www/html/index.php

EXPOSE 8080

# -S: run built-in server
# -t: document root directory
ENTRYPOINT ["php", "-S", "0.0.0.0:8080", "-t", "/var/www/html"]
