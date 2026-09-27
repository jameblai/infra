{
  pkgs,
  username,
  ...
}:
let
  mediaCheckout = "/home/${username}/media";
  mediaRoot = "/srv/media";
  vpnEnvFile = "${mediaRoot}/secrets/vpn.env";
in
{
  virtualisation.docker.enable = true;

  environment.systemPackages = [ pkgs.docker-compose ];

  users.groups.media.gid = 994;
  users.users.${username}.extraGroups = [ "media" ];

  systemd.tmpfiles.rules = [
    "d ${mediaRoot} 0750 ${username} media -"
    "d ${mediaRoot}/appdata 0770 ${username} media -"
    "d ${mediaRoot}/appdata/gluetun 0770 ${username} media -"
    "d ${mediaRoot}/appdata/jellyfin 0770 ${username} media -"
    "d ${mediaRoot}/appdata/jellyfin/cache 0770 ${username} media -"
    "d ${mediaRoot}/appdata/jellyfin/config 0770 ${username} media -"
    "d ${mediaRoot}/appdata/lidarr 0770 ${username} media -"
    "d ${mediaRoot}/appdata/navidrome 0770 ${username} media -"
    "d ${mediaRoot}/appdata/navidrome/backups 0770 ${username} media -"
    "d ${mediaRoot}/appdata/prowlarr 0770 ${username} media -"
    "d ${mediaRoot}/appdata/qbittorrent 0770 ${username} media -"
    "d ${mediaRoot}/appdata/radarr 0770 ${username} media -"
    "d ${mediaRoot}/appdata/sonarr 0770 ${username} media -"
    "d ${mediaRoot}/appdata/soularr 0770 ${username} media -"
    "d ${mediaRoot}/appdata/slskd 0770 ${username} media -"
    "d ${mediaRoot}/data 2775 ${username} media -"
    "d ${mediaRoot}/data/library 2775 ${username} media -"
    "d ${mediaRoot}/data/library/movies 2775 ${username} media -"
    "d ${mediaRoot}/data/library/music 2775 ${username} media -"
    "d ${mediaRoot}/data/library/tv 2775 ${username} media -"
    "d ${mediaRoot}/data/torrents 2775 ${username} media -"
    "d ${mediaRoot}/data/torrents/incomplete 2775 ${username} media -"
    "d ${mediaRoot}/data/torrents/movies 2775 ${username} media -"
    "d ${mediaRoot}/data/torrents/music 2775 ${username} media -"
    "d ${mediaRoot}/data/torrents/tv 2775 ${username} media -"
    "d ${mediaRoot}/data/soulseek 2775 ${username} media -"
    "d ${mediaRoot}/data/soulseek/complete 2775 ${username} media -"
    "d ${mediaRoot}/data/soulseek/incomplete 2775 ${username} media -"
    "d ${mediaRoot}/secrets 0700 ${username} media -"
  ];

  blair.tailscaleServe.backends = {
    jellyfin = 8096;
    lidarr = 8686;
    navidrome = 4533;
    prowlarr = 9696;
    qbittorrent = 8080;
    radarr = 7878;
    sonarr = 8989;
    slskd = 5030;
    soularr = 8265;
  };

  systemd.services.tailscale-serve = {
    after = [ "media.service" ];
    wants = [ "media.service" ];
  };

  systemd.services.media = {
    description = "Media Docker Compose stack";
    wantedBy = [ "multi-user.target" ];
    after = [
      "docker.service"
      "network-online.target"
    ];
    requires = [ "docker.service" ];
    wants = [ "network-online.target" ];

    unitConfig = {
      ConditionPathExists = [
        "${mediaCheckout}/compose.yaml"
        vpnEnvFile
      ];
      RequiresMountsFor = mediaCheckout;
    };

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      WorkingDirectory = mediaCheckout;
      ExecStartPre = "${pkgs.docker-compose}/bin/docker-compose config --quiet";
      ExecStart = "${pkgs.docker-compose}/bin/docker-compose up --detach --remove-orphans";
      ExecStop = "${pkgs.docker-compose}/bin/docker-compose down";
      TimeoutStartSec = "30min";
      TimeoutStopSec = 120;
    };
  };
}
