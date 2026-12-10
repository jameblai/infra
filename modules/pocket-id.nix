{ config, ... }:
let
  pocketIdHost = "id.blair.nz";
  pocketIdBackend = "http://127.0.0.1:1411";
  pocketIdProxyHeaders = ''
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $remote_addr;
    proxy_set_header X-Forwarded-Proto https;
    proxy_set_header X-Forwarded-Host $host;
    proxy_set_header Forwarded "";
  '';
in
{
  sops.secrets.pocket-id-encryption-key = {
    sopsFile = ../secrets/pocket-id-encryption-key;
    format = "binary";
    restartUnits = [ "pocket-id.service" ];
  };

  networking.hosts."127.0.0.1" = [ pocketIdHost ];

  services.pocket-id = {
    enable = true;
    credentials.ENCRYPTION_KEY = config.sops.secrets.pocket-id-encryption-key.path;
    settings = {
      APP_URL = "https://${pocketIdHost}";
      HOST = "127.0.0.1";
      ACTORS_HOST = "127.0.0.1";
      DB_CONNECTION_STRING = "${config.services.pocket-id.dataDir}/pocket-id.db";
      TRUST_PROXY = true;
      ANALYTICS_DISABLED = true;
    };
  };

  services.nginx.virtualHosts.${pocketIdHost} = {
    enableACME = true;
    acmeRoot = null;
    onlySSL = true;
    extraConfig = ''
      limit_req zone=general burst=40 nodelay;
      limit_conn conn_per_ip 30;
    '';
    locations."^~ /setup".extraConfig = "return 404;";
    locations."^~ /api/signup/setup".extraConfig = "return 404;";
    locations."^~ /api/webauthn" = {
      proxyPass = pocketIdBackend;
      extraConfig = ''
        limit_req zone=auth burst=10 nodelay;
        ${pocketIdProxyHeaders}
      '';
    };
    locations."^~ /api/one-time-access-token" = {
      proxyPass = pocketIdBackend;
      extraConfig = ''
        limit_req zone=auth burst=10 nodelay;
        ${pocketIdProxyHeaders}
      '';
    };
    locations."/" = {
      proxyPass = pocketIdBackend;
      extraConfig = pocketIdProxyHeaders;
    };
  };
}
