FROM alpine:3.22

RUN apk update && \
    apk add --no-cache nginx \
    && rm -rf  /var/cache/apk/*

COPY ./tools/nginx.conf /etc/nginx/nginx.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
