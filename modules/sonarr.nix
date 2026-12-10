{ lib, ... }:
let
  sonarrState = "/srv/media/appdata/sonarr";
in
{
  services.sonarr = {
    enable = true;
    user = "jamesblair";
    group = "media";
    dataDir = sonarrState;
    settings.server = {
      bindaddress = "127.0.0.1";
      port = 8989;
    };
  };

  systemd.tmpfiles.rules = [ "d ${sonarrState} 0770 jamesblair media -" ];

  systemd.services.sonarr = {
    after = [ "media.service" ];
    unitConfig.ConditionPathExists = "${sonarrState}/sonarr.db";
    serviceConfig = {
      UMask = lib.mkForce "0002";
      ProtectSystem = "strict";
      ReadWritePaths = [
        sonarrState
        "/srv/media/data"
      ];
      BindPaths = [ "/srv/media/data:/data" ];
    };
  };
}
