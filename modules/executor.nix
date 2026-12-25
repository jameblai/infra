{ lib, ... }:
{
  virtualisation.oci-containers = {
    backend = "docker";
    containers.executor = {
      image = "ghcr.io/usefulsoftwareco/executor-selfhost:2.0.0-beta.109@sha256:62882969d234dfad455df0a56aad3786af3ea1f570645289987cd62865b82558";
      ports = [ "127.0.0.1:4400:4400" ];
      volumes = [ "/var/lib/executor:/app/data" ];
      environment.BETTER_AUTH_URL = "https://executor.tail1251eb.ts.net";
      extraOptions = [ "--init" ];
    };
  };

  # Executor can exit cleanly when it should be restarted.
  systemd.services.docker-executor.serviceConfig.Restart = lib.mkForce "always";
}
