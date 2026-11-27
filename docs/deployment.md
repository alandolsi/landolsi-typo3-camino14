# Deployment

Seit 27.11.2026 läuft camino14.landolsi.de in **Coolify** auf kundenland.de
(vorher CloudPanel auf host7, per GitHub Action + rsync – entfernt).

## Ablauf

```
Push auf main → in Coolify „Deploy“ (App camino14, Projekt „Landolsi Webdesign“ / „Kunden-Websites“)
   → Docker-Build aus dem Dockerfile (PHP 8.5, Apache, composer install --no-dev)
   → Healthcheck → Rolling Update
```

## Aufbau

| Teil | Wo |
|---|---|
| Code | Docker-Image aus diesem Repo (`Dockerfile`, `docker/`) |
| Datenbank | Coolify-MariaDB `camino14-db` (camdb), Zugang über Env `TYPO3_DB_*` → `docker/additional.php` |
| `config/system/settings.php` | Coolify-Datei-Mount (nicht im Repo) |
| fileadmin, typo3temp, var | Docker-Volumes |
| Backup | Coolify, täglich 02:10 nach MinIO |

Lokale Entwicklung weiter mit DDEV.
