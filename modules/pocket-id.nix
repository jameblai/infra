{ config, ... }:
let
  pocketIdHost = "id.blair.nz";
  pocketIdPort = 1411;
in
{
  sops.secrets.pocket-id-encryption-key = {
    sopsFile = ../secrets/pocket-id-encryption-key;
    format = "binary";
    restartUnits = [ "pocket-id.service" ];
  };

  # Forgejo reaches the same OIDC issuer without going through WAN hairpin NAT.
  networking.hosts."127.0.0.1" = [ pocketIdHost ];

  services.pocket-id = {
    enable = true;
    credentials.ENCRYPTION_KEY = config.sops.secrets.pocket-id-encryption-key.path;
    settings = {
      APP_URL = "https://${pocketIdHost}";
      HOST = "127.0.0.1";
      PORT = pocketIdPort;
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
    # The first admin is enrolled. Never expose unauthenticated setup, even if
    # Pocket ID starts with a new database after an incomplete restore.
    locations."^~ /setup".extraConfig = "return 404;";
    locations."^~ /api/signup/setup".extraConfig = "return 404;";
    locations."/" = {
      proxyPass = "http://127.0.0.1:${toString pocketIdPort}";
      extraConfig = ''
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Proto https;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header Forwarded "";
      '';
    };
  };
}
