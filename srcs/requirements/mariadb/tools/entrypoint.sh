#!/bin/bash
set -e

# Lecture des mots de passe depuis les Docker secrets
DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

# S'assurer que les dossiers appartiennent bien à l'utilisateur mysql
mkdir -p /run/mysqld
chown -R mysql:mysql /var/lib/mysql /run/mysqld

# Initialisation uniquement si la base de données n'existe pas encore
if [ ! -d "/var/lib/mysql/${DB_NAME}" ]; then
    echo "MariaDB: Initializing..."

    # Création des tables système par défaut dans /var/lib/mysql
    mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null

    # Démarrage temporaire de MariaDB en arrière-plan pour configurer les comptes
    mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking &
    pid="$!"

    # Attente que le serveur temporaire soit prêt à recevoir des requêtes
    until mysqladmin ping --silent; do
        sleep 1
    done

    # Configuration SQL : mot de passe root, création de la base et de l'utilisateur WordPress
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

    # Arrêt propre du serveur temporaire
    mysqladmin -u root -p"${DB_ROOT_PASSWORD}" shutdown
    wait "$pid"

    echo "MariaDB: successfully initialized."
fi

# Démarrage définitif de MariaDB au premier plan (PID 1)
exec mysqld --user=mysql --datadir=/var/lib/mysql --console
