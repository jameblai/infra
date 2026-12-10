{ config, lib, pkgs, ... }:
let
  appdata = "/srv/media/appdata";
  dataArrService = name: {
    enable = true;
    user = "jamesblair";
    group = "media";
    dataDir = "${appdata}/${name}";
    settings.server.bindaddress = "127.0.0.1";
  };
  dataArrUnit = name: {
    serviceConfig = {
      UMask = lib.mkForce "0002";
      ProtectSystem = "strict";
      ReadWritePaths = [
        "${appdata}/${name}"
        "/srv/media/data"
      ];
      BindPaths = [ "/srv/media/data:/data" ];
    };
  };
in
{
  services = {
    prowlarr = {
      enable = true;
      settings.server.bindaddress = "127.0.0.1";
    };
    radarr = dataArrService "radarr";
    sonarr = dataArrService "sonarr";
  };

  systemd.tmpfiles.settings."10-radarr"."${appdata}/radarr".d.mode = lib.mkForce "0770";

  sops.secrets."recyclarr.env" = {
    sopsFile = ../secrets/recyclarr.env;
    format = "dotenv";
  };
  environment.systemPackages = [ pkgs.recyclarr ];
  environment.etc."recyclarr/recyclarr.yml".source = ../media/recyclarr.yml;

  systemd.services = {
    prowlarr = {
      unitConfig.RequiresMountsFor = lib.mkForce [ "${appdata}/prowlarr" ];
      serviceConfig = {
        DynamicUser = lib.mkForce false;
        User = "jamesblair";
        Group = "media";
        UMask = "0002";
        StateDirectory = lib.mkForce null;
        ProtectSystem = "strict";
        ReadWritePaths = [ "${appdata}/prowlarr" ];
        ExecStart = lib.mkForce "${lib.getExe config.services.prowlarr.package} -nobrowser -data=${appdata}/prowlarr";
      };
    };
    radarr = dataArrUnit "radarr";
    sonarr = dataArrUnit "sonarr";
    recyclarr = {
      description = "Recyclarr TRaSH Guides sync";
      after = [
        "radarr.service"
        "sonarr.service"
        "network-online.target"
      ];
      wants = [ "network-online.target" ];
      environment = {
        RECYCLARR_CONFIG_DIR = "${appdata}/recyclarr";
        RECYCLARR_CREATE_CONFIG = "false";
        DOTNET_EnableDiagnostics = "0";
      };
      serviceConfig = {
        Type = "oneshot";
        User = "jamesblair";
        Group = "media";
        UMask = "0002";
        EnvironmentFile = config.sops.secrets."recyclarr.env".path;
        ExecStart = "${lib.getExe pkgs.recyclarr} sync --config /etc/recyclarr/recyclarr.yml";
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
        ReadWritePaths = [ "${appdata}/recyclarr" ];
      };
    };
  };

  systemd.timers.recyclarr = {
    description = "Weekly Recyclarr sync";
    wantedBy = [ "timers.target" ];
    partOf = [ "recyclarr.service" ];
    timerConfig = {
      OnCalendar = "Sun *-*-* 04:00:00";
      Persistent = true;
      RandomizedDelaySec = "5m";
    };
  };
}
