FROM alpine:3.22

RUN apk update && \
    apk add --no-cache nginx \
    && rm -rf  /var/cache/apk/*

RUN mkdir -p /var/www/html
COPY ./www /var/www/html
RUN chown -R nginx:nginx /var/www/html

COPY ./tools/nginx.conf /etc/nginx/nginx.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
