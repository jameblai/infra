{ ... }:
{
  virtualisation.oci-containers = {
    backend = "docker";
    containers.openspeedtest = {
      image = "openspeedtest/latest:latest";
      ports = [ "127.0.0.1:3000:3000" ];
    };
  };

  blair.tailscaleServe.backends.openspeedtest = 3000;

  systemd.services.tailscale-serve = {
    after = [ "docker-openspeedtest.service" ];
    wants = [ "docker-openspeedtest.service" ];
  };
}
