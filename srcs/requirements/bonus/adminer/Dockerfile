FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    php8.2-cli \
    php8.2-mysql \
    curl \
    ca-certificates \
    && mkdir -p /var/www/html \
    && curl -fsSL "https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php" -o /var/www/html/index.php \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html
EXPOSE 8080

CMD ["php", "-S", "0.0.0.0:8080", "-t", "/var/www/html"]