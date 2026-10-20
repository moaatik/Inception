#!/bin/bash

mkdir -p /var/www/html
cd /var/www/html

if [ ! -f latest.tar.gz ]; then
	curl -O https://wordpress.org/latest.tar.gz
fi

if [ ! -d wordpress ]; then
	tar -xvf latest.tar.gz
fi

cp -a wordpress/. .
rm -rf wordpress latest.tar.gz

cp wp-config-sample.php wp-config.php

sed -i "s/database_name_here/$MYSQL_DATABASE/g" wp-config.php
sed -i "s/username_here/$MYSQL_USER/g" wp-config.php
sed -i "s/password_here/$MYSQL_PASSWORD/g" wp-config.php
sed -i "s/localhost/mariadb:$MARIADB_LISTENING_PORT/g" wp-config.php

until mariadb-admin ping -h mariadb -P $MARIADB_LISTENING_PORT -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent; do
	echo "Waiting for MariaDB..."
	sleep 2
done

if ! wp core is-installed --allow-root; then
	wp core install \
		--url="$WP_URL" \
		--title="$WP_TITLE" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_password="$WP_ADMIN_PASSWORD" \
		--admin_email="$WP_ADMIN_EMAIL" \
		--allow-root
fi

if ! wp user get "$WP_USER_LOGIN" --allow-root >/dev/null 2>&1; then
	wp user create \
		"$WP_USER_LOGIN" \
		"$WP_USER_EMAIL" \
		--user_pass="$WP_USER_PASS" \
		--allow-root
fi

sed -i 's|listen = .*|listen = 0.0.0.0:9000|' /etc/php/*/fpm/pool.d/www.conf

chown -R www-data:www-data /var/www/html

exec /usr/sbin/php-fpm* -F
