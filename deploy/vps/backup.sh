#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${BACKUP_DIR:?Répertoire de sauvegarde requis}"
: "${PGSERVICE:?Service libpq requis}"
: "${BACKUP_RECIPIENT:?Identifiant de clé publique GPG requis}"
mkdir -p "$BACKUP_DIR"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
stamp=$(date -u +%Y%m%dT%H%M%SZ)
pg_dump --format=custom --no-owner --no-acl --file="$work/database.dump"
tar -C /var/www/sibea/shared -czf "$work/storage.tar.gz" storage/app
tar -C "$work" -cf - database.dump storage.tar.gz | gpg --batch --encrypt --recipient "$BACKUP_RECIPIENT" --output "$BACKUP_DIR/sibea-$stamp.tar.gpg.partial"
mv "$BACKUP_DIR/sibea-$stamp.tar.gpg.partial" "$BACKUP_DIR/sibea-$stamp.tar.gpg"
echo "Sauvegarde créée. Transférer hors serveur et tester la restauration."
