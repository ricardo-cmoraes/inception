





## mariadb

To configure the mariadb, we need first to create the `mariadb-server.cnf` file that has the main configuration of the server such as `user`, `port`, `storage directory`, `socket file`, and enable connetion through the network.

``` text
[mysqld]
user = mysql
port = 3306
datadir = /var/lib/mysql
socket = /run/mysqld/mysqld.sock
bind-address = 0.0.0.0
skip-networking = 0
```

* **datadir** : sets the directory where the data will be stored.

* **socket** : A server on the same machine can be reached without the network stack. On Linux and macOS, MariaDB Shell connects through the server's Unix socket file. The default socket file is used for connection.

* [**bind-address**](https://mariadb.com/docs/server/mariadb-quickstart-guides/mariadb-remote-connection-guide) : This directive specifies the IP address the server listens on. By default, for security, many MariaDB packages bind to 127.0.0.1 (localhost). This means the server will only accept connections originating from the server machine itself via the loopback interface. Remote connections will fail. To allow connections from other hosts, you must either comment out the bind-address directive (making MariaDB listen on all available network interfaces, i.e., 0.0.0.0 for IPv4), or set it to a specific public IP address of the server.

* [**skip-networking**](https://mariadb.com/docs/server/mariadb-quickstart-guides/mariadb-remote-connection-guide): If this directive is enabled, MariaDB will not listen for TCP/IP connections at all. All interaction must be through local mechanisms like Unix sockets or named pipes.

During the container build, we only create the image. Once the container is running, we need to initialize MariaDB by either creating a new storage volume for the database or using an existing one. To achieve this, we will create a Bash script to run at container startup, ensuring it initializes inside the container using its own files.

``` text
#!/bin/sh
set -e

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

```


## RESOURCES

* [**Sever options and bind-address**](https://mariadb.com/kb/en/server-system-variables/): Official documentation on how parameters such as `bind-address`, `skip-networking`, `port`, and `socket` function within the `my.cnf` file.