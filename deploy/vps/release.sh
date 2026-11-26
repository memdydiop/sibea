#!/usr/bin/env bash
set -euo pipefail
umask 0027
base=/var/www/sibea
: "${SIBEA_REPO:?URL du dépôt requise}"
sha=${1:?SHA du commit requis}
[[ "$sha" =~ ^[0-9a-f]{40}$ ]] || exit 1
[[ $(id -un) == sibea ]] || { echo "Exécuter comme sibea"; exit 1; }
test -s "$base/shared/.env"
exec 9>"$base/shared/deploy.lock"
flock -n 9
release="$base/releases/$sha"
[[ ! -e "$release" ]] || { echo "Release déjà présente"; exit 1; }
git clone --no-checkout "$SIBEA_REPO" "$release"
cd "$release"
git checkout --detach "$sha"
ln -s "$base/shared/.env" .env
rm -rf storage
ln -s "$base/shared/storage" storage
composer install --no-dev --prefer-dist --no-interaction --optimize-autoloader
composer check-platform-reqs --no-dev
npm ci
npm run build
php8.4 artisan storage:link
php8.4 artisan config:cache
php8.4 artisan view:cache
# Les migrations sont manuelles après sauvegarde et validation.
php8.4 artisan migrate:status
chgrp -R www-data "$release/bootstrap/cache"
chmod -R g+rwX "$release/bootstrap/cache"
chmod -R g+rX "$release"
ln -s "$release" "$base/current.next"
mv -Tf "$base/current.next" "$base/current"
php8.4 artisan queue:restart
echo "Release activée. Vérifier /up, le worker et les journaux."
