#!/bin/sh
set -e

# Lecture du mot de passe DB depuis le même Docker secret que MariaDB
DB_PASSWORD=$(cat /run/secrets/db_password)

# 1. Attendre que le conteneur MariaDB soit prêt
until mariadb -h mariadb -u"${DB_USER}" -p"${DB_PASSWORD}" -e "SELECT 1;" >/dev/null 2>&1; do
    echo "En attente de MariaDB..."
    sleep 2
done

# 2. Installer WordPress uniquement s'il n'est pas déjà présent
if [ ! -f /var/www/html/wp-config.php ]; then
    echo "Installation de WordPress..."

    wp core download --path=/var/www/html --allow-root

    wp config create \
        --path=/var/www/html \
        --dbname="${DB_NAME}" \
        --dbuser="${DB_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root
# Installation du site et création de l'administrateur (sans "admin" dans le login)
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root

    # Création du deuxième utilisateur (exigence stricte du sujet Inception)
    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --role=author \
        --user_pass="${WP_USER_PASSWORD}" \
        --allow-root

	wp config set WP_REDIS_HOST "redis" --allow-root --path=/var/www/html
	wp config set WP_REDIS_PORT 6379 --raw --allow-root --path=/var/www/html
	wp config set WP_CACHE true --raw --allow-root --path=/var/www/html
	wp plugin install redis-cache --activate --allow-root --path=/var/www/html
	wp redis enable --allow-root --path=/var/www/html
fi

# 3. Donner les droits à www-data sur tout le dossier WordPress
chown -R www-data:www-data /var/www/html

# 4. Lancer PHP-FPM au premier plan (PID 1)
exec php-fpm8.2 -F
