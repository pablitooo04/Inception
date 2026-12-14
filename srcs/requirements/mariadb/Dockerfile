FROM debian:bookworm

RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y mariadb-server && \
    rm -rf /var/lib/apt/lists/*

# Création du dossier pour le socket de communication interne de MariaDB
RUN mkdir -p /run/mysqld && \
    chown -R mysql:mysql /run/mysqld

# Copie de la configuration réseau (écoute sur 0.0.0.0:3306)
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Copie et droits d'exécution du script de démarrage
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
