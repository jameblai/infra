{
  config,
  lib,
  pkgs,
  ...
}:
let
  backends = {
    jellyfin = 8096;
    prowlarr = 9696;
    qbittorrent = 8080;
    radarr = 7878;
    sonarr = 8989;
  };
  tailscale = "${config.services.tailscale.package}/bin/tailscale";
  serveConfig = pkgs.writeText "tailscale-media-services.json" (
    builtins.toJSON {
      version = "0.0.1";
      services = lib.mapAttrs' (
        name: port:
        lib.nameValuePair "svc:${name}" {
          advertised = true;
          endpoints."tcp:443" = "http://127.0.0.1:${toString port}";
        }
      ) backends;
    }
  );
in
{
  systemd.services.tailscale-media-services = {
    description = "Tailscale Serve media services";
    wantedBy = [ "multi-user.target" ];
    after = [
      "media.service"
      "tailscaled.service"
    ];
    requires = [ "tailscaled.service" ];
    wants = [ "media.service" ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStartPre = "${tailscale} wait --timeout=60s";
      ExecStart = "${tailscale} serve set-config --all ${serveConfig}";
      ExecStop = "${tailscale} serve reset";
    };
  };
}
