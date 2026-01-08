FROM alpine:3.22

# --no-cache: does not store the cached packages, minimizing image size
RUN apk update && \
    apk add --no-cache nginx

COPY ./tools/nginx.conf  /etc/nginx/nginx.conf
COPY ./certs /etc/nginx/certs

# /run/nginx/: where nginx stores temp files required for exec. This is where nginx.pid is stored
# /var/lib/nginx: where nginx stores temp cached data or support data required by the server
RUN mkdir -p /run/nginx/ /var/lib/nginx && \
    chown -R nginx:nginx /var/lib/nginx && \
    chmod 755 /var/lib/nginx

EXPOSE 443

# -g: add directive directly to nginx conf
# - deamon off: executes nginx in the foreground (main process with PID 1), preventing it from being stopped by docker
CMD ["nginx", "-g", "daemon off;"]

# apk automatically creates a user and a group (called 'nginx') to handle worker processes as non root
# alpine is configured to use this user automatically
