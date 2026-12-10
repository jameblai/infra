{ config, lib, ... }:
let
  prowlarrState = "/srv/media/appdata/prowlarr";
  prowlarr = config.services.prowlarr;
in
{
  services.prowlarr = {
    enable = true;
    settings.server = {
      bindaddress = "127.0.0.1";
      port = 9696;
    };
  };

  systemd.tmpfiles.rules = [ "d ${prowlarrState} 0770 jamesblair media -" ];

  systemd.services.prowlarr = {
    after = [ "media.service" ];
    unitConfig = {
      ConditionPathExists = "${prowlarrState}/prowlarr.db";
      RequiresMountsFor = lib.mkForce [ prowlarrState ];
    };
    serviceConfig = {
      DynamicUser = lib.mkForce false;
      User = "jamesblair";
      Group = "media";
      UMask = "0002";
      StateDirectory = lib.mkForce null;
      ProtectSystem = "strict";
      ReadWritePaths = [ prowlarrState ];
      ExecStart = lib.mkForce "${lib.getExe prowlarr.package} -nobrowser -data=${prowlarrState}";
    };
  };
}
