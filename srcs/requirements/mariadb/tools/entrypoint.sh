#!/bin/bash
set -e

DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

# set user mysql for tables and daemon files
mkdir -p /run/mysqld
chown -R mysql:mysql /var/lib/mysql /run/mysqld


if [ ! -d "/var/lib/mysql/${DB_NAME}" ]; then
    echo "MariaDB: Initializing..."

    mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null

    # temp server for config
    mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking &
    pid="$!" # save the pid

    until mysqladmin ping --silent; do
        sleep 1
    done

    # security and configuration
    mysql -u root << EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
DELETE FROM mysql.user WHERE User='';
DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;
CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';
FLUSH PRIVILEGES;
EOF

    # stop the temp server
    mysqladmin -u root -p"${DB_ROOT_PASSWORD}" shutdown
    wait "$pid"

    echo "MariaDB: successfully initialized."
fi

# last lauch (PID 1)
exec mysqld --user=mysql --datadir=/var/lib/mysql --console
