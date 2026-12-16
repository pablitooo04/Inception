# User guide

## Services

The stack provides WordPress behind HTTPS, MariaDB for its database, Redis caching, Adminer for database administration, FTP access to WordPress files, a static site, and cAdvisor for container monitoring.

## Start and stop

From the project directory, run `make` to build and start everything. Use `make stop` to pause containers, `make start` to resume, or `make down` to stop and remove containers. `make ps` shows service status and `make logs` follows logs.

## Access and credentials

Open `https://your-login.42.fr` (use the domain configured in `srcs/.env`). The WordPress login is at `/wp-admin`; Adminer is at `/adminer`, the static page at `/static/`, and cAdvisor at `/cadvisor/`. The domain must resolve to the host machine, and the browser may warn about the self-signed HTTPS certificate.

WordPress admin and author credentials, and FTP credentials, are set in `srcs/.env`. Database credentials are in `secrets/db_password.txt` and `secrets/db_root_password.txt`. Use the database name and user from `srcs/.env` to log into Adminer; choose server `mariadb`. Keep credentials private.

## Check services

Run `make ps` and `make logs` from the project directory. You can also open the site and the service pages above to confirm they respond.
