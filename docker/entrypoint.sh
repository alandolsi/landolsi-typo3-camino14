#!/bin/bash
set -e
cd /var/www/html

mkdir -p var/cache var/lock var/log var/session public/typo3temp public/fileadmin
chown -R www-data:www-data var public/typo3temp public/fileadmin

# Ohne settings.php (Coolify-Datei-Mount) kann TYPO3 nicht starten
if [ ! -s config/system/settings.php ]; then
    echo "FEHLER: config/system/settings.php fehlt (Coolify Persistent File)" >&2
fi

su -s /bin/bash www-data -c "php vendor/bin/typo3 cache:flush" || true
su -s /bin/bash www-data -c "php vendor/bin/typo3 extension:setup" || true

exec apache2-foreground
