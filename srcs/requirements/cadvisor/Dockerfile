FROM debian:bullseye

RUN apt update -y \
    && apt install wget -y \
    && wget https://github.com/google/cadvisor/releases/download/v0.55.0/cadvisor-v0.55.0-linux-amd64

RUN chmod +x cadvisor-v0.55.0-linux-amd64

EXPOSE 8080

CMD ["./cadvisor-v0.55.0-linux-amd64"]

