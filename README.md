





## mariadb
MariaDB is an open-source relational database management system. It emerged in 2009 as a fork of MySQL.

### mariadb-server.cnf
To configure the mariadb, we need first to create the `mariadb-server.cnf` file that has the main configuration of the server such as `user`, `port`, `storage directory`, `socket file`, and enable connection through the network.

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

* **socket** : Specifies the Unix socket file used for local connections without going through the network stack. On Linux and macOS, the `mariadb` client uses this socket automatically when connecting to `localhost` (or when no host is specified), whereas connecting to `127.0.0.1` forces a TCP/IP connection.

* [**bind-address**](https://mariadb.com/docs/server/mariadb-quickstart-guides/mariadb-remote-connection-guide) : This directive specifies the IP address the server listens on. By default, for security, many MariaDB packages bind to 127.0.0.1 (localhost). This means the server will only accept connections originating from the server machine itself via the loopback interface. Remote connections will fail. To allow connections from other hosts, you must either comment out the bind-address directive (making MariaDB listen on all available network interfaces, i.e., 0.0.0.0 for IPv4), or set it to a specific public IP address of the server.

* [**skip-networking**](https://mariadb.com/docs/server/mariadb-quickstart-guides/mariadb-remote-connection-guide): If this directive is enabled, MariaDB will not listen for TCP/IP connections at all. All interaction must be through local mechanisms like Unix sockets or named pipes.

### init_db.sh

During the container build, we only create the image. Once the container is running, we need to initialize MariaDB by either creating a new storage volume for the database or using an existing one. To achieve this, we will create a POSIX shell script to run at container startup, ensuring it initializes inside the container using its own files.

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

* `mariadb-install-db` [options](https://mariadb.com/docs/server/clients-and-utilities/deployment-tools/mariadb-install-db#user-username): `mariadb-install-db` initializes the MariaDB data directory and creates the system tables in the mysql database, if they do not exist. MariaDB uses these tables to manage privileges, roles, and plugins. It also uses them to provide the data for the help command in the mariadb client.
`mariadb-install-db` works by starting MariaDB Server's `mariadbd` process in `--bootstrap` mode and sending commands to create the system tables and their content.

    * `--user=username`: The login username to use for running mariadbd. Files and directories created by mariadbd is owned by this user. You must be root to use this option. By default, mariadbd runs using your current login name and files and directories that it creates is owned by you.
    * `--basedir=path`: The path to the MariaDB installation directory.
    * `--datadir=path`: The path to the MariaDB data directory.

* `mariadb` [init.sql](https://mariadb.com/docs/server/reference/sql-statements/account-management-sql-statements) : We need to setup the entire mariadb server with the corrects users and password according the project. This scripts guarantee that we can set these info while the bootstrap is running. So, when we finally exec the mariadb, all the users and passwords were set.


## nginx

## word press



## RESOURCES

* [**Server options and bind-address**](https://mariadb.com/kb/en/server-system-variables/): Official documentation on how parameters such as `bind-address`, `skip-networking`, `port`, and `socket` function within the `my.cnf` file.