{ config, pkgs, ... }:
{
  sops.secrets."backup.env" = {
    sopsFile = ../secrets/backup.env;
    format = "dotenv";
  };

  services.restic.backups.nightly = {
    repository = "s3:s3.ap-southeast-2.amazonaws.com/jameblai-ardelia-backups";
    environmentFile = config.sops.secrets."backup.env".path;
    initialize = true;
    paths = [ "/srv/media/appdata" ];
    exclude = [
      "*.db"
      "*.db-shm"
      "*.db-wal"
      "/srv/media/appdata/jellyfin/cache"
    ];
    backupPrepareCommand = ''
      find /srv/media/appdata -name '*.db' ! -name logs.db -exec ${pkgs.sqlite}/bin/sqlite3 {} ".backup '{}.bak'" \;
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
