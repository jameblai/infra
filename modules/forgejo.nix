{ config, lib, pkgs, ... }:
let
  forgejoHost = "git.blair.nz";
  forgejo = config.services.forgejo;
  # Templates target Forgejo 17 (tested on 17.0.2); review on Forgejo major bumps.
  forgejoGithubTheme =
    let
      version = "1.8.0";
      baseUrl = "https://github.com/whereareiam/forgejo-github-theme/releases/download/${version}";
      base = pkgs.fetchurl {
        url = "${baseUrl}/theme-github-base.tar.gz";
        hash = "sha256-EYgoZf9nodtIvWYxbxMAZpC1nZRfMSEekmXxuaSJBqw=";
      };
      templates = pkgs.fetchurl {
        url = "${baseUrl}/theme-github-templates.tar.gz";
        hash = "sha256-pPPyNojFY2xFGIU2ufcw6OPUnPlud54ZlmdXqmpsGzI=";
      };
      wording = pkgs.fetchurl {
        url = "${baseUrl}/theme-github-wording.tar.gz";
        hash = "sha256-7X6wkTp5CaQiAOhl/Axm3yKwltcSGmCGwZDZqzY2v0I=";
      };
    in
    pkgs.runCommand "forgejo-github-theme-${version}" { } ''
      mkdir -p "$out/public/assets/css"
      tar -xzf "${templates}" -C "$out"
      tar -xzf "${wording}" -C "$out"
      tar -xzf "${base}" -C "$out/public/assets/css"
    '';
  forgejoBackend = "127.0.0.1:${toString forgejo.settings.server.HTTP_PORT}";
  forgejoRouterSocket = "/run/nginx/forgejo-router.sock";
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
  assertions = [
    {
      assertion = lib.versions.major forgejo.package.version == "17";
      message = "forgejo-github-theme 1.8.0 templates target Forgejo 17; update the theme before upgrading Forgejo to ${forgejo.package.version}.";
    }
  ];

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
      ui = {
        THEMES = "github-auto,github-light,github-dark,github-soft-dark";
        DEFAULT_THEME = "github-auto";
      };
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
      actions.ENABLED = false;
      log.LOGGER_ACCESS_MODE = "console";
    };
  };

  systemd.tmpfiles.rules = [
    "L+ '${forgejo.customDir}/public' - - - - ${forgejoGithubTheme}/public"
    "L+ '${forgejo.customDir}/templates' - - - - ${forgejoGithubTheme}/templates"
  ];

  systemd.services.forgejo.restartTriggers = [ forgejoGithubTheme ];

  services.anubis.instances.forgejo = {
    group = config.services.nginx.group;
    settings = {
      TARGET = "unix://${forgejoRouterSocket}";
      REDIRECT_DOMAINS = forgejoHost;
      OG_PASSTHROUGH = true;
      SERVE_ROBOTS_TXT = true;
      XFF_STRIP_PRIVATE = false;
    };
  };

  services.nginx.virtualHosts = {
    ${forgejoHost} = {
      enableACME = true;
      acmeRoot = null;
      onlySSL = true;
      extraConfig = ''
        limit_req zone=general burst=60 nodelay;
        limit_conn conn_per_ip 30;
      '';
      locations."/".extraConfig = ''
        ${forgejoProxyHeaders "$remote_addr"}
        proxy_set_header X-TLS-SNI-Name $ssl_server_name;
        proxy_http_version 1.1;
        proxy_request_buffering off;
        proxy_pass http://unix:${config.services.anubis.instances.forgejo.settings.BIND};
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
