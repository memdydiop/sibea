# Migration SIBEA vers VPS — préproduction

Ne pas fusionner avec master avant validation. Aucun secret dans Git.
Ubuntu 24.04, PHP 8.4, PostgreSQL 18, Node 22.18+ (22.x), Composer 2.
Scripts modèles à tester sur un VPS vierge.

1. Installer les paquets avec install.sh. Vérifier les dépôts tiers et installer Node via une source fiable. Créer un rôle PostgreSQL non-superutilisateur, une base sibea, un accès local et une clé SSH de déploiement en lecture seule. Prévoir une clé GPG de sauvegarde.
2. Créer /var/www/sibea/shared/.env (640, sibea:www-data), recopier les paramètres indispensables. Conserver APP_KEY, APP_PREVIOUS_KEYS, PASSKEYS_USER_HANDLE_SECRET, APP_URL canonique, SMTP et paramètres métier. Retirer DB_URL Cloud si présent. Ne pas exécuter composer setup ni key:generate.
3. Exporter avec pg_dump -Fc --no-owner --no-acl, restaurer dans une base vide avec pg_restore --exit-on-error --no-owner --no-acl. Vérifier extensions, séquences, nombres de lignes et table migrations. En test, neutraliser SMTP réel, worker et scheduler.
4. Inventorier media.disk, media.conversions_disk et URL persistées. Copier tous les objets du bucket (originaux/conversions), vérifier intégrité. Pour passage au local, préparer un mapping exact vers un disque public ou privé selon sensibilité; adapter Spatie et références sur la copie uniquement. FILESYSTEM_DISK seul ne suffit pas. Ne pas publier les documents privés.
5. Exécuter release.sh comme sibea avec SIBEA_REPO et SHA vérifié. Vérifier droits PHP-FPM et fichiers partagés. Installer nginx.conf, vérifier nginx -t, puis activer le vhost. TLS via certbot après validation DNS ou challenge DNS préalable. Préproduction protégée et non indexée.
6. Installer supervisor.conf et sibea.cron seulement après validation et arrêt des consommateurs Cloud. Vérifier queue:failed, /up, uploads WebP/PDF, passkeys, rôles, CRM, invitations, SMTP. Examiner migrate:status; sauvegarder avant toute migration manuelle.
7. backup.sh exige PGSERVICE et clé publique GPG, identifiants libpq hors Git (0600). Copier résultat hors VPS. Sauvegarder aussi .env séparément, chiffré. Tester restauration sur base vierge; programmer et surveiller les sauvegardes quotidiennes.
8. Bascule: réduire TTL, geler écritures et scheduler Cloud, traiter ou transférer jobs, dernière exportation/copie, validation, DNS, HTTPS, démarrage unique des workers. Préserver MX/SPF/DKIM/DMARC. Maintenir Cloud sans écritures jusqu'à confirmation.
9. Retour arrière: conserver ancienne release et sauvegarde cohérente. Après nouvelles écritures, ne pas repointer DNS vers base obsolète sans réconciliation. Pas de résiliation avant validation.

Les migrations restent manuelles. CI/CD à activer après création des accès SSH et secrets. backup.sh ne transfère pas automatiquement les sauvegardes hors serveur.
