{ config, lib, pkgs, ... }:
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
    paths =
      [ "/srv/media/appdata" ]
      ++ lib.optionals forgejo.enable [
        forgejo.stateDir
        "${sqliteBackupDir}/forgejo.db.bak"
      ]
      ++ lib.optionals pocketId.enable [
        pocketId.dataDir
        "${sqliteBackupDir}/pocket-id.db.bak"
      ];
    exclude = [
      "*.db"
      "*.db-shm"
      "*.db-wal"
      "*.db-journal"
      "/srv/media/appdata/jellyfin/cache"
    ];
    backupPrepareCommand = ''
      find /srv/media/appdata -name '*.db' ! -name logs.db -exec ${pkgs.sqlite}/bin/sqlite3 {} ".backup '{}.bak'" \;

      # Make a consistent SQLite copy before restic reads the application's state.
      backup_sqlite() (
        install -d -m 0700 '${sqliteBackupDir}' || exit 1
        sqlite_backup=$(mktemp '${sqliteBackupDir}/backup.XXXXXX') || exit 1
        trap 'rm -f -- "$sqlite_backup"' EXIT
        ${pkgs.sqlite}/bin/sqlite3 -readonly "$1" ".backup '$sqlite_backup'" || exit 1
        mv -fT -- "$sqlite_backup" "$2"
      )
    '' + lib.optionalString forgejo.enable ''
      backup_sqlite '${forgejo.database.path}' '${sqliteBackupDir}/forgejo.db.bak' || exit 1
    '' + lib.optionalString pocketId.enable ''
      backup_sqlite '${pocketId.settings.DB_CONNECTION_STRING}' '${sqliteBackupDir}/pocket-id.db.bak' || exit 1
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
