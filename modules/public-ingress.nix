{ config, lib, ... }:
{
  sops.secrets.cloudflare-dns-token = {
    sopsFile = ../secrets/cloudflare-dns-token;
    format = "binary";
    restartUnits = lib.mapAttrsToList
      (host: _: "acme-order-renew-${host}.service")
      config.security.acme.certs;
  };

  security.acme = {
    acceptTerms = true;
    defaults = {
      dnsProvider = "cloudflare";
      credentialFiles.CLOUDFLARE_DNS_API_TOKEN_FILE = config.sops.secrets.cloudflare-dns-token.path;
    };
  };

  networking.firewall.interfaces.eno1.allowedTCPPorts = [ 443 ];

  services.nginx = {
    enable = true;
    recommendedOptimisation = true;
    recommendedTlsSettings = true;
    clientMaxBodySize = "100m";
    defaultListenAddresses = [ "0.0.0.0" ];
    commonHttpConfig = ''
      geo $rate_limit_exempt {
        default 0;
        127.0.0.1/32 1;
        ::1/128 1;
      }

      map $rate_limit_exempt $limit_key {
        default $binary_remote_addr;
        1 "";
      }

      limit_req_zone  $limit_key zone=general:10m rate=10r/s;
      limit_req_zone  $limit_key zone=auth:10m    rate=2r/s;
      limit_conn_zone $limit_key zone=conn_per_ip:10m;

      limit_req_status  429;
      limit_conn_status 429;
    '';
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
