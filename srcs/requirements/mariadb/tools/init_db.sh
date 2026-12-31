#!/bin/sh
set -e

DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
DB_PASSWORD=$(cat /run/secrets/db_password)

mkdir -p /run/mysqld /var/lib/mysql
chown -R mysql:mysql /run/mysqld /var/lib/mysql

if [ ! -d "/var/lib/mysql/mysql" ]; then
	echo "Inicializando banco de dados MariaDB..."
	rm -rf /var/lib/mysql/*
	mariadb-install-db --user=mysql --basedir=/usr --datadir=/var/lib/mysql --skip-test-db

	cat << EOF > /tmp/init.sql
USE mysql;
FLUSH PRIVILEGES;

ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';

CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';

FLUSH PRIVILEGES;
EOF

	mariadbd --user=mysql --datadir=/var/lib/mysql --bootstrap < /tmp/init.sql
	rm -f /tmp/init.sql
	echo "MariaDB configurado com sucesso."
fi

exec mariadbd --user=mysql --datadir=/var/lib/mysql --console
