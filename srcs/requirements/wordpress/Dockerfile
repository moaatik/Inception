FROM debian:bookworm

RUN apt update && apt install -y php8.2-fpm php8.2-mysql php8.2-gd curl mariadb-client

RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

COPY ./tools/setup.sh /setup.sh

RUN chmod +x /setup.sh

CMD ["/setup.sh"]
