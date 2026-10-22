FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    php8.2-cli \
    php8.2-mysql \
    curl \
    ca-certificates \
    bash \
    && rm -rf /var/lib/apt/lists/*

COPY tools/adminer_setup.sh /usr/local/bin/adminer_setup.sh

RUN chmod +x /usr/local/bin/adminer_setup.sh

WORKDIR /var/www/adminer

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/adminer_setup.sh"]
