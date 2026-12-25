{ config, pkgs, ... }:
let
  forgejo = config.services.forgejo;
  pocketId = config.services.pocket-id;
  sqliteBackupDir = "/var/lib/restic-sqlite";
in
{
  sops.secrets."backup.env" = {
    sopsFile = ../secrets/backup.env;
    format = "dotenv";
  };

  services.restic.backups.nightly = {
    repository = "s3:s3.ap-southeast-2.amazonaws.com/ardelia-backups";
    environmentFile = config.sops.secrets."backup.env".path;
    initialize = true;
    paths = [
      "/srv/media/appdata"
      forgejo.stateDir
      "${sqliteBackupDir}/forgejo.db.bak"
      pocketId.dataDir
      "${sqliteBackupDir}/pocket-id.db.bak"
      "${sqliteBackupDir}/francis.db.bak"
      "${sqliteBackupDir}/executor.tar"
    ];
    exclude = [
      "*.db"
      "*.db-shm"
      "*.db-wal"
      "*.db-journal"
      "/srv/media/appdata/jellyfin/cache"
      pocketId.settings.CACHE_PATH
    ];
    backupPrepareCommand = ''
      set -euo pipefail
      umask 077

      install -d -m 0700 '${sqliteBackupDir}'

      backup_sqlite() (
        sqlite_backup=$(mktemp '${sqliteBackupDir}/backup.XXXXXX')
        trap 'rm -f -- "$sqlite_backup"' EXIT
        ${pkgs.sqlite}/bin/sqlite3 -readonly "$1" ".backup '$sqlite_backup'"
        mv -fT -- "$sqlite_backup" "$2"
      )

      find /srv/media/appdata -name '*.db' ! -name logs.db -print0 | while IFS= read -r -d "" db; do
        backup_sqlite "$db" "$db.bak"
      done

      backup_sqlite '${forgejo.database.path}' '${sqliteBackupDir}/forgejo.db.bak'
      backup_sqlite '${pocketId.settings.DB_CONNECTION_STRING}/pocket-id.db' '${sqliteBackupDir}/pocket-id.db.bak'
      backup_sqlite '${pocketId.settings.DB_CONNECTION_STRING}/francis.db' '${sqliteBackupDir}/francis.db.bak'

      # Executor's embedded database can only be copied safely while stopped.
      (
        trap 'systemctl start docker-executor.service' EXIT
        systemctl stop docker-executor.service
        ${pkgs.gnutar}/bin/tar -C /var/lib/executor -cf '${sqliteBackupDir}/executor.tar' .
      )
    '';
    backupCleanupCommand = ''
      ${pkgs.curl}/bin/curl -fsS -m 10 "$HEALTHCHECK_URL$([ "$SERVICE_RESULT" = success ] || echo /fail)"
    '';
    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 4"
      "--keep-monthly 6"
    ];
    timerConfig = {
      OnCalendar = "03:00";
      Persistent = true;
    };
  };
}
