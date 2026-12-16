# Developer guide

## Setup

Install Docker Engine with the Compose plugin and GNU Make. From the repository root, create `srcs/.env` (loaded by Compose) with these keys:

```env
DOMAIN_NAME=your-login.42.fr
DB_NAME=wordpress
DB_USER=wpuser
WP_TITLE=Inception
WP_ADMIN_USER=siteadmin
WP_ADMIN_PASSWORD=change-me
WP_ADMIN_EMAIL=admin@example.com
WP_USER=author
WP_USER_PASSWORD=change-me-too
WP_USER_EMAIL=author@example.com
FTP_USER=ftpuser
FTP_PASSWORD=change-this
```

Create `secrets/db_password.txt` and `secrets/db_root_password.txt` with the database and root passwords. Keep these files private. Add `127.0.0.1 your-login.42.fr` to `/etc/hosts` (replace the domain to match `DOMAIN_NAME`).

## Build and manage

Run `make` or `make up` to create the data directories, build images, and start the Compose stack. Useful commands: `make ps`, `make logs`, `make stop`, `make start`, and `make down`. `make clean` removes containers, images, and Compose volumes; `make fclean` also deletes project data and prunes Docker volumes. `make re` rebuilds from scratch.

MariaDB files persist in `/home/$USER/data/mariadb`; WordPress files persist in `/home/$USER/data/wordpress`. Both are bind-mounted Compose volumes, so `make down` preserves them. `make fclean` deletes them.
