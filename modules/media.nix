{ config, lib, ... }:
let
  docker = "${config.virtualisation.docker.package}/bin/docker";
  tailscale = "${config.services.tailscale.package}/bin/tailscale";
  # Package only files Compose uses; documentation edits must not reload the stack.
  mediaComposeSource = lib.fileset.toSource {
    root = ../media;
    fileset = lib.fileset.unions [
      ../media/compose.yaml
      ../media/gluetun/auth-config.toml
      ../media/port-sync/qbit-port-sync.py
      ../media/recyclarr.yml
    ];
  };
  up = "${docker} compose -f ${mediaComposeSource}/compose.yaml up --detach --remove-orphans";
  root = "/srv/media";
  dirs =
    mode: paths: map (path: "d ${root}/${path} ${mode} jamesblair media -") paths;
  apps = {
    jellyfin = 8096;
    prowlarr = 9696;
    qbittorrent = 8080;
    radarr = 7878;
    sonarr = 8989;
  };
in
{
  virtualisation.docker.enable = true;

  users.groups.media.gid = 994;
  users.users.jamesblair.extraGroups = [ "media" ];

  systemd.tmpfiles.rules =
    dirs "0750" [ "" ]
    ++ dirs "0770" [
      "appdata"
      "appdata/gluetun"
      "appdata/jellyfin/cache"
      "appdata/jellyfin/config"
      "appdata/prowlarr"
      "appdata/qbittorrent"
      "appdata/radarr"
      "appdata/sonarr"
    ]
    ++ dirs "2775" [
      "data/library/movies"
      "data/library/tv"
      "data/torrents/incomplete"
      "data/torrents/movies"
      "data/torrents/tv"
    ];

  sops.secrets = {
    "vpn.env" = {
      sopsFile = ../secrets/vpn.env;
      format = "dotenv";
      reloadUnits = [ "media.service" ];
    };
    "recyclarr.env" = {
      sopsFile = ../secrets/recyclarr.env;
      format = "dotenv";
      reloadUnits = [ "media.service" ];
    };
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
    description = "Media apps via Tailscale Serve";
    wantedBy = [ "multi-user.target" ];
    requires = [ "tailscaled.service" ];
    wants = [ "media.service" ];
    after = [
      "tailscaled.service"
      "media.service"
    ];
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
