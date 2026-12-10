{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.blair.tailscaleServe;
  tailscale = "${config.services.tailscale.package}/bin/tailscale";
  # `serve set-config` currently loses the HTTPS listener metadata and exposes
  # the HTTP backend directly on port 443, so configure TLS through the CLI.
  serveScript = pkgs.writeShellScript "tailscale-serve" (
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        name: port:
        "${tailscale} serve --yes --service=svc:${name} --https=443 http://127.0.0.1:${toString port}"
      ) cfg.backends
    )
  );
in
{
  options.blair.tailscaleServe.backends = lib.mkOption {
    type = lib.types.attrsOf lib.types.port;
    default = { };
    example = {
      jellyfin = 8096;
    };
    description = ''
      Loopback backends to advertise as Tailscale Services. Each attribute
      `name = port` is served at `https://name.<tailnet>.ts.net`; the service
      must already exist and be approved in the Tailscale admin console.
    '';
  };

  config = lib.mkIf (cfg.backends != { }) {
    systemd.services.tailscale-serve = {
      description = "Local services via Tailscale Serve";
      wantedBy = [ "multi-user.target" ];
      after = [ "tailscaled.service" ];
      requires = [ "tailscaled.service" ];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStartPre = "${tailscale} wait --timeout=60s";
        ExecStart = serveScript;
        ExecStop = "${tailscale} serve reset";
      };
    };
  };
}
