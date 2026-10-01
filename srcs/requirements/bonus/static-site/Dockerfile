FROM debian:bullseye

RUN apt-get update && apt-get install -y --no-install-recommends \
    nodejs \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY app /app

EXPOSE 3000

CMD ["node", "server.js"]
