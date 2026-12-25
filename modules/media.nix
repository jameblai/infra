{ config, lib, ... }:
let
  docker = "${config.virtualisation.docker.package}/bin/docker";
  tailscale = "${config.services.tailscale.package}/bin/tailscale";
  mediaComposeSource = lib.fileset.toSource {
    root = ../media;
    fileset = lib.fileset.unions [
      ../media/compose.yaml
      ../media/gluetun/auth-config.toml
      ../media/port-sync/qbit-port-sync.py
    ];
  };
  up = "${docker} compose -f ${mediaComposeSource}/compose.yaml up --detach --remove-orphans --wait --wait-timeout 300";
  root = "/srv/media";
  dirs =
    mode: paths: map (path: "d ${root}/${path} ${mode} jamesblair media -") paths;
  apps = {
    executor = 4400;
    jellyfin = 8096;
    prowlarr = 9696;
    qbittorrent = 8080;
    radarr = 7878;
    sonarr = 8989;
  };
in
{
  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      flags = [
        "--all"
        "--filter=until=168h"
      ];
    };
    daemon.settings = {
      log-driver = "local";
      log-opts = {
        max-size = "10m";
        max-file = "3";
      };
    };
  };

  users.groups.media.gid = 994;
  users.users.jamesblair.extraGroups = [ "media" ];

  systemd.tmpfiles.rules =
    dirs "0750" [ "" ]
    ++ dirs "0770" [
      "appdata"
      "appdata/gluetun"
      "appdata/prowlarr"
      "appdata/qbittorrent"
      "appdata/radarr"
      "appdata/recyclarr"
      "appdata/sonarr"
    ]
    ++ dirs "2775" [
      "data/library/movies"
      "data/library/tv"
      "data/torrents/incomplete"
      "data/torrents/movies"
      "data/torrents/tv"
    ];

  sops.secrets."vpn.env" = {
    sopsFile = ../secrets/vpn.env;
    format = "dotenv";
    reloadUnits = [ "media.service" ];
  };

  systemd.services.media = {
    description = "Media Docker Compose stack";
    wantedBy = [ "multi-user.target" ];
    requires = [ "docker.service" ];
    wants = [ "network-online.target" ];
    after = [
      "docker.service"
      "network-online.target"
    ];
    reloadIfChanged = true;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = up;
      ExecReload = up;
      ExecStop = "${docker} compose -p media down";
      TimeoutStartSec = "30min";
    };
  };

  systemd.services.tailscale-serve = {
    description = "Apps via Tailscale Serve";
    wantedBy = [ "multi-user.target" ];
    requires = [ "tailscaled.service" ];
    after = [ "tailscaled.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStartPre = "${tailscale} wait --timeout=60s";
      ExecStart = map (
        name: "${tailscale} serve --yes --service=svc:${name} --https=443 http://127.0.0.1:${toString apps.${name}}"
      ) (builtins.attrNames apps);
      ExecStop = "${tailscale} serve reset";
    };
  };
}
