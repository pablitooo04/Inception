#!/bin/sh
set -e

if ! id "${FTP_USER}" >/dev/null 2>&1; then
    useradd -m -s /bin/bash "${FTP_USER}"
    echo "${FTP_USER}:${FTP_PASSWORD}" | chpasswd
    usermod -aG www-data "${FTP_USER}"
fi

mkdir -p /var/run/vsftpd/empty
chmod -R g+w /var/www/html

exec vsftpd /etc/vsftpd.conf