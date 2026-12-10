{ config, ... }:
let
  docker = "${config.virtualisation.docker.package}/bin/docker";
  tailscale = "${config.services.tailscale.package}/bin/tailscale";
  root = "/srv/media";
  dirs =
    mode: paths: map (path: "d ${root}/${path} ${mode} jamesblair media -") paths;
  # Each app is served at https://<name>.<tailnet>.ts.net; approve new
  # services in the Tailscale admin console.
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
    ++ dirs "0700" [ "secrets" ]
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

  systemd.services.media = {
    description = "Media Docker Compose stack";
    wantedBy = [ "multi-user.target" ];
    requires = [ "docker.service" ];
    wants = [ "network-online.target" ];
    after = [
      "docker.service"
      "network-online.target"
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      WorkingDirectory = "/home/jamesblair/media";
      ExecStart = "${docker} compose up --detach --remove-orphans";
      ExecStop = "${docker} compose down";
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
      # `serve set-config` drops the HTTPS listener, so use the CLI.
      ExecStart = map (
        name: "${tailscale} serve --yes --service=svc:${name} --https=443 http://127.0.0.1:${toString apps.${name}}"
      ) (builtins.attrNames apps);
      ExecStop = "${tailscale} serve reset";
    };
  };
}
