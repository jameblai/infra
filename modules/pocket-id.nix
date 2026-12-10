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

  networking.hosts."127.0.0.1" = [ pocketIdHost ];

  services.pocket-id = {
    enable = true;
    credentials = {
      ENCRYPTION_KEY = config.sops.secrets.pocket-id-encryption-key.path;
      SMTP_USER = config.sops.secrets.pocket-id-smtp-user.path;
      SMTP_PASSWORD = config.sops.secrets.pocket-id-smtp-password.path;
    };
    settings = {
      APP_URL = "https://${pocketIdHost}";
      HOST = "127.0.0.1";
      ACTORS_HOST = "127.0.0.1";
      DB_CONNECTION_STRING = "${config.services.pocket-id.dataDir}/pocket-id.db";
      TRUST_PROXY = true;
      ANALYTICS_DISABLED = true;
      UI_CONFIG_DISABLED = true;
      SMTP_HOST = "email-smtp.ap-southeast-2.amazonaws.com";
      SMTP_PORT = 465;
      SMTP_FROM = "id@blair.nz";
      SMTP_TLS = "tls";
      EMAIL_LOGIN_NOTIFICATION_MODE = "browserRecognition";
      EMAIL_ONE_TIME_ACCESS_AS_ADMIN_ENABLED = true;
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
