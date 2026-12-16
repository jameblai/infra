{ config, pkgs, ... }:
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
  sops.secrets = {
    pocket-id-encryption-key = {
      sopsFile = ../secrets/pocket-id-encryption-key;
      format = "binary";
      restartUnits = [ "pocket-id.service" ];
    };
    pocket-id-smtp-user = {
      sopsFile = ../secrets/pocket-id-smtp.yaml;
      key = "user";
      restartUnits = [ "pocket-id.service" ];
    };
    pocket-id-smtp-password = {
      sopsFile = ../secrets/pocket-id-smtp.yaml;
      key = "password";
      restartUnits = [ "pocket-id.service" ];
    };
  };

  services.pocket-id = {
    enable = true;
    package = pkgs.callPackage ../packages/pocket-id.nix { };
    credentials = {
      ENCRYPTION_KEY = config.sops.secrets.pocket-id-encryption-key.path;
      SMTP_USER = config.sops.secrets.pocket-id-smtp-user.path;
      SMTP_PASSWORD = config.sops.secrets.pocket-id-smtp-password.path;
    };
    settings = {
      APP_URL = "https://${pocketIdHost}";
      HOST = "127.0.0.1";
      CLUSTER_ADDRESS = "127.0.0.1";
      DB_CONNECTION_STRING = config.services.pocket-id.dataDir;
      CACHE_PATH = "${config.services.pocket-id.dataDir}/cache";
      TRUST_PROXY = true;
      ANALYTICS_DISABLED = true;
      UI_CONFIG_DISABLED = true;
      SMTP_ENABLED = true;
      SMTP_HOST = "email-smtp.ap-southeast-2.amazonaws.com";
      SMTP_PORT = 465;
      SMTP_FROM = "id@blair.nz";
      SMTP_TLS = "tls";
      # Keep these for the first v3 start so the upgrade can migrate user preferences.
      EMAIL_LOGIN_NOTIFICATION_MODE = "browserRecognition";
      EMAIL_API_KEY_EXPIRATION_ENABLED = true;
      EMAIL_VERIFICATION = "optional";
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
