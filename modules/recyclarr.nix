{ config, lib, pkgs, ... }:
let
  recyclarrState = "/srv/media/appdata/recyclarr";
in
{
  sops.secrets."recyclarr.env" = {
    sopsFile = ../secrets/recyclarr.env;
    format = "dotenv";
  };

  environment.systemPackages = [ pkgs.recyclarr ];
  environment.etc."recyclarr/recyclarr.yml".source = ../media/recyclarr.yml;

  systemd.tmpfiles.rules = [ "d ${recyclarrState} 0770 jamesblair media -" ];

  systemd.services.recyclarr = {
    description = "Recyclarr TRaSH Guides sync";
    after = [
      "media.service"
      "radarr.service"
      "sonarr.service"
      "network-online.target"
    ];
    wants = [ "network-online.target" ];
    environment = {
      RECYCLARR_CONFIG_DIR = recyclarrState;
      RECYCLARR_DATA_DIR = recyclarrState;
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
      PrivateDevices = true;
      ProtectHostname = true;
      ProtectClock = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
        "AF_UNIX"
      ];
      NoNewPrivileges = true;
      RestrictSUIDSGID = true;
      RemoveIPC = true;
      ReadWritePaths = [ recyclarrState ];
      CapabilityBoundingSet = "";
      LockPersonality = true;
      RestrictRealtime = true;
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
