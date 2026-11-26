#!/usr/bin/env bash
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Exécuter en root"; exit 1; }
. /etc/os-release
[[ "$ID" == ubuntu && "$VERSION_ID" == 24.04 ]] || { echo "Ubuntu 24.04 requis"; exit 1; }
apt-get update
apt-get install -y ca-certificates curl gnupg software-properties-common git nginx supervisor cron unzip ufw certbot python3-certbot-nginx postgresql-common
add-apt-repository -y ppa:ondrej/php
/usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y
apt-get update
apt-get install -y php8.4-cli php8.4-fpm php8.4-pgsql php8.4-mbstring php8.4-xml php8.4-curl php8.4-zip php8.4-gd php8.4-intl php8.4-bcmath php8.4-imagick postgresql-18 postgresql-client-18 composer
id sibea >/dev/null 2>&1 || adduser --disabled-password --gecos '' sibea
usermod -aG www-data sibea
install -d -o sibea -g www-data -m 2750 /var/www/sibea /var/www/sibea/releases /var/www/sibea/shared
for dir in storage storage/app storage/app/public storage/app/private storage/framework storage/framework/cache storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs; do
    install -d -o sibea -g www-data -m 2770 "/var/www/sibea/shared/$dir"
done
install -m 0644 "$(dirname "$0")/php.ini" /etc/php/8.4/fpm/conf.d/99-sibea.ini
systemctl restart php8.4-fpm
echo "Installer Node 22 >=22.18 via une source vérifiée; vérifier composer, php et node. Créer le rôle PostgreSQL et préparer .env selon le guide."
