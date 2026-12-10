{ config, lib, pkgs, ... }:
let
  jellyfinState = "/srv/media/appdata/jellyfin";
  jellyfin = config.services.jellyfin;
  jellyfinNetworkConfig = pkgs.writeText "jellyfin-network.xml" ''
    <NetworkConfiguration>
      <InternalHttpPort>8096</InternalHttpPort>
      <AutoDiscovery>false</AutoDiscovery>
      <EnableIPv6>false</EnableIPv6>
      <LocalNetworkAddresses>
        <string>127.0.0.1</string>
      </LocalNetworkAddresses>
    </NetworkConfiguration>
  '';
in
{
  services.jellyfin = {
    enable = true;
    user = "jamesblair";
    group = "media";
    dataDir = "${jellyfinState}/config";
    cacheDir = "${jellyfinState}/cache";
    hardwareAcceleration = {
      enable = true;
      type = "vaapi";
      device = "/dev/dri/renderD128";
    };
  };

  systemd.services.jellyfin = {
    after = [ "media.service" ];
    unitConfig.ConditionPathExists = "${jellyfin.dataDir}/data/jellyfin.db";
    serviceConfig = {
      ProtectHome = true;
      ProtectSystem = lib.mkForce "strict";
      SupplementaryGroups = [ "render" ];
      ExecStart = lib.mkForce "${lib.getExe jellyfin.package} --datadir /config --configdir /config/config --cachedir /cache --logdir /config/log";
      ReadWritePaths = [ jellyfinState ];
      BindPaths = [
        "${jellyfin.dataDir}:/config"
        "${jellyfin.cacheDir}:/cache"
      ];
      BindReadOnlyPaths = [
        "${jellyfinNetworkConfig}:/config/config/network.xml"
        "/srv/media/data/library:/data/library"
      ];
    };
  };
}
