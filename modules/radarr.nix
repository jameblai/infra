{ lib, ... }:
let
  radarrState = "/srv/media/appdata/radarr";
in
{
  services.radarr = {
    enable = true;
    user = "jamesblair";
    group = "media";
    dataDir = radarrState;
    settings.server = {
      bindaddress = "127.0.0.1";
      port = 7878;
    };
  };

  systemd.tmpfiles.settings."10-radarr".${radarrState}.d.mode = lib.mkForce "0770";

  systemd.services.radarr = {
    after = [ "media.service" ];
    unitConfig.ConditionPathExists = "${radarrState}/radarr.db";
    serviceConfig = {
      UMask = lib.mkForce "0002";
      ProtectSystem = "strict";
      ReadWritePaths = [
        radarrState
        "/srv/media/data"
      ];
      BindPaths = [ "/srv/media/data:/data" ];
    };
  };
}
