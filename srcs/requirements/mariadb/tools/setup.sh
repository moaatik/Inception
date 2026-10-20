#!/bin/bash

sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' \
	/etc/mysql/mariadb.conf.d/50-server.cnf

sed -i "/^\[mysqld\]/a port = $MARIADB_LISTENING_PORT" /etc/mysql/mariadb.conf.d/50-server.cnf

mysqld_safe &

while ! mysqladmin ping --silent; do
	sleep 1
done

echo "MariaDB started"

mysql -u root -e "CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;"

mysql -u root -e "CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';"

mysql -u root -e "GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';"

mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '$MYSQL_ROOT_PASSWORD';"

mysqladmin -u root -p"$MYSQL_ROOT_PASSWORD" shutdown

exec mariadbd --user=mysql --port=$MARIADB_LISTENING_PORT
