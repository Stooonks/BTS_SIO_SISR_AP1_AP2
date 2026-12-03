#!/bin/bash
# Sauvegarde quotidienne GLPI : base de données + documents + configuration (rétention 7 jours)
set -euo pipefail
umask 077   # les archives contiennent glpicrypt.key et l'accès à la base : lisibles par root seulement
DEST=/var/backups/glpi
TS=$(date +%Y%m%d-%H%M)
mkdir -p "$DEST"
chmod 700 "$DEST"
mysqldump --single-transaction --routines --triggers glpi | gzip > "$DEST/glpi-db-$TS.sql.gz"
# Ne garder que les dossiers qui existent : un dossier absent (ex. _documents tant qu'aucune
# pièce jointe n'a été déposée) faisait échouer tar, et seule la configuration était sauvegardée.
DIRS=(etc/glpi)
for d in var/lib/glpi/_documents var/lib/glpi/_pictures var/lib/glpi/_plugins var/lib/glpi/_inventories; do
  [ -d "/$d" ] && DIRS+=("$d")
done
tar -czf "$DEST/glpi-files-$TS.tar.gz" -C / "${DIRS[@]}"
find "$DEST" -type f -mtime +7 -delete
logger -t glpi-backup "Sauvegarde GLPI OK : $DEST/glpi-db-$TS.sql.gz"
