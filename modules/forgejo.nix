{ config, lib, pkgs, ... }:
let
  forgejoHost = "git.blair.nz";
  forgejo = config.services.forgejo;
  forgejoBackend = "127.0.0.1:${toString forgejo.settings.server.HTTP_PORT}";
  forgejoRouterSocket = "/run/nginx/forgejo-router.sock";
  forgejoSigningKey = "${forgejo.stateDir}/signing/ed25519";
  forgejoAnubisProxy = ''
    ${forgejoProxyHeaders "$remote_addr"}
    proxy_set_header X-TLS-SNI-Name $forgejo_sni_name;
    proxy_http_version 1.1;
    proxy_request_buffering off;
    proxy_pass http://unix:${config.services.anubis.instances.forgejo.settings.BIND};
  '';
  forgejoProxyHeaders = clientAddress: ''
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP ${clientAddress};
    proxy_set_header X-Forwarded-For ${clientAddress};
    proxy_set_header X-Forwarded-Host $host;
    proxy_set_header X-Forwarded-Proto https;
    proxy_set_header Forwarded "";
  '';
in
{
  sops.secrets = {
    forgejo-smtp-user = {
      sopsFile = ../secrets/forgejo-smtp.yaml;
      key = "user";
      restartUnits = [ "forgejo.service" ];
    };
    forgejo-smtp-password = {
      sopsFile = ../secrets/forgejo-smtp.yaml;
      key = "password";
      restartUnits = [ "forgejo.service" ];
    };
  };

  networking.firewall.interfaces.eno1.allowedTCPPorts = [ 2222 ];

  services.forgejo = {
    enable = true;
    package = pkgs.forgejo;
    database.type = "sqlite3";
    secrets.mailer = {
      USER = config.sops.secrets.forgejo-smtp-user.path;
      PASSWD = config.sops.secrets.forgejo-smtp-password.path;
    };
    settings = {
      DEFAULT.APP_NAME = "Forgejo";
      server = {
        DOMAIN = forgejoHost;
        ROOT_URL = "https://${forgejoHost}/";
        HTTP_ADDR = "127.0.0.1";
        START_SSH_SERVER = true;
        BUILTIN_SSH_SERVER_USER = "git";
        SSH_DOMAIN = forgejoHost;
        SSH_LISTEN_HOST = "0.0.0.0";
        SSH_LISTEN_PORT = 2222;
        SSH_PORT = 22;
        LANDING_PAGE = "explore";
      };
      "ui.meta".AUTHOR = "Forgejo";
      picture.DISABLE_GRAVATAR = true;
      other = {
        SHOW_FOOTER_VERSION = false;
        SHOW_FOOTER_TEMPLATE_LOAD_TIME = false;
      };
      mailer = {
        ENABLED = true;
        PROTOCOL = "smtps";
        SMTP_ADDR = "email-smtp.ap-southeast-2.amazonaws.com";
        SMTP_PORT = 465;
        FROM = "Forgejo <git@blair.nz>";
      };
      security = {
        REVERSE_PROXY_LIMIT = 1;
        REVERSE_PROXY_TRUSTED_PROXIES = "127.0.0.1/32";
      };
      session.COOKIE_SECURE = true;
      service = {
        DISABLE_REGISTRATION = true;
        ENABLE_INTERNAL_SIGNIN = false;
        ENABLE_NOTIFY_MAIL = true;
      };
      "repository.signing" = {
        FORMAT = "ssh";
        SIGNING_KEY = "${forgejoSigningKey}.pub";
        SIGNING_NAME = "Forgejo";
        SIGNING_EMAIL = "git@blair.nz";
      };
      actions = {
        ENABLED = true;
        DEFAULT_ACTIONS_URL = "https://github.com";
        ARTIFACT_RETENTION_DAYS = 30;
        LOG_RETENTION_DAYS = 90;
      };
      log.LOGGER_ACCESS_MODE = "console";
    };
  };

  systemd.services.forgejo = {
    path = [ pkgs.openssh ];
    preStart = lib.mkBefore ''
      if [ ! -e ${forgejoSigningKey} ]; then
        mkdir -p "$(dirname ${forgejoSigningKey})"
        ssh-keygen -q -t ed25519 -N "" -C "Forgejo <git@blair.nz>" -f ${forgejoSigningKey}
      fi
    '';
  };

  systemd.tmpfiles.rules = [
    "r '${forgejo.customDir}/public' - - - - -"
    "r '${forgejo.customDir}/templates' - - - - -"
  ];

  services.anubis.instances.forgejo = {
    group = config.services.nginx.group;
    settings = {
      TARGET = "unix://${forgejoRouterSocket}";
      REDIRECT_DOMAINS = forgejoHost;
      OG_PASSTHROUGH = true;
      SERVE_ROBOTS_TXT = true;
      XFF_STRIP_PRIVATE = false;
    };
    policy.settings.thresholds = [
      {
        name = "minimal-suspicion";
        expression = "weight <= 0";
        action = "ALLOW";
      }
      {
        name = "mild-suspicion";
        expression.all = [
          "weight > 0"
          "weight < 10"
        ];
        action = "CHALLENGE";
        challenge = {
          algorithm = "metarefresh";
          difficulty = 4;
        };
      }
      {
        name = "moderate-suspicion";
        expression.all = [
          "weight >= 10"
          "weight < 20"
        ];
        action = "CHALLENGE";
        challenge = {
          algorithm = "fast";
          difficulty = 4;
        };
      }
      {
        name = "high-suspicion";
        expression = "weight >= 20";
        action = "CHALLENGE";
        challenge = {
          algorithm = "fast";
          difficulty = 6;
        };
      }
    ];
  };

  # Anubis checks for domain fronting by comparing this name with the host.
  services.nginx.commonHttpConfig = ''
    map $ssl_server_name $forgejo_sni_name {
      default "invalid";
      "" "";
      ${forgejoHost} ${forgejoHost};
    }
  '';

  services.nginx.virtualHosts = {
    ${forgejoHost} = {
      enableACME = true;
      acmeRoot = null;
      onlySSL = true;
      locations."^~ /assets/".extraConfig = forgejoAnubisProxy;
      locations."/".extraConfig = ''
        limit_req zone=general burst=60 nodelay;
        limit_conn conn_per_ip 30;
        ${forgejoAnubisProxy}
      '';
    };
    "forgejo-router" = {
      listen = [{ addr = "unix:${forgejoRouterSocket}"; }];
      locations."/" = {
        proxyPass = "http://${forgejoBackend}";
        extraConfig = ''
          ${forgejoProxyHeaders "$http_x_real_ip"}
          proxy_http_version 1.1;
          proxy_request_buffering off;
        '';
      };
    };
  };
}
