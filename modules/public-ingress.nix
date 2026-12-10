{ config, lib, ... }:
{
  sops.secrets.bunny-api-key = {
    sopsFile = ../secrets/bunny-api-key;
    format = "binary";
    restartUnits = lib.mapAttrsToList
      (host: _: "acme-order-renew-${host}.service")
      config.security.acme.certs;
  };

  security.acme = {
    acceptTerms = true;
    defaults = {
      dnsProvider = "bunny";
      credentialFiles.BUNNY_API_KEY_FILE = config.sops.secrets.bunny-api-key.path;
    };
  };

  # WAN TCP 443 -> 443. DNS-01 does not need a port 80 listener.
  networking.firewall.interfaces.eno1.allowedTCPPorts = [ 443 ];

  services.nginx = {
    enable = true;
    recommendedOptimisation = true;
    recommendedTlsSettings = true;
    clientMaxBodySize = "100m";
    defaultListenAddresses = [ "0.0.0.0" ];
    virtualHosts."reject-unknown-https" = {
      default = true;
      rejectSSL = true;
      listen = [
        {
          addr = "0.0.0.0";
          port = 443;
          ssl = true;
        }
      ];
    };
  };
}
