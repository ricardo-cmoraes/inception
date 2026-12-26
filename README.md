





mariadb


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


## RESOURCES

* [**Opções de servidor e bind-address**](https://mariadb.com/kb/en/server-system-variables/): Documentação oficial do MariaDB explicando como bind-address, skip-networking, port e socket funcionam no my.cnf.