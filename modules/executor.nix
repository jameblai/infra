{ lib, ... }:
{
  virtualisation.oci-containers = {
    backend = "docker";
    containers.executor = {
      image = "ghcr.io/usefulsoftwareco/executor-selfhost:2.0.0-beta.110@sha256:2a8c8dd7ee471080c64fc440b967060e7430aa50a899314d3bf9baaace3e28a9";
      ports = [ "127.0.0.1:4400:4400" ];
      volumes = [ "/var/lib/executor:/app/data" ];
      environment.BETTER_AUTH_URL = "https://executor.tail1251eb.ts.net";
      extraOptions = [ "--init" ];
    };
  };

  # Executor can exit cleanly when it should be restarted.
  systemd.services.docker-executor.serviceConfig.Restart = lib.mkForce "always";
}
