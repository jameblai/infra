{ config, ... }:
let
  forgejoHost = "git.blair.nz";
  forgejo = config.services.forgejo;
  forgejoBackend = "127.0.0.1:${toString forgejo.settings.server.HTTP_PORT}";
  forgejoRouterSocket = "/run/nginx/forgejo-router.sock";
  # The outer nginx vhost replaces client-supplied forwarding headers.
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
  # WAN TCP 22 -> 2222. Tailscale SSH is separate.
  networking.firewall.interfaces.eno1.allowedTCPPorts = [ 2222 ];

  services.forgejo = {
    enable = true;
    database.type = "sqlite3";
    settings = {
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
      };
      security = {
        REVERSE_PROXY_LIMIT = 1;
        REVERSE_PROXY_TRUSTED_PROXIES = "127.0.0.1/32";
      };
      session.COOKIE_SECURE = true;
      service = {
        DISABLE_REGISTRATION = true;
        ENABLE_INTERNAL_SIGNIN = false;
      };
      actions.ENABLED = false;
      log.ENABLE_ACCESS_LOG = true;
    };
  };

  services.anubis.instances.forgejo = {
    # nginx needs access to the group-writable Anubis Unix socket.
    group = config.services.nginx.group;
    settings = {
      TARGET = "unix://${forgejoRouterSocket}";
      XFF_STRIP_PRIVATE = false;
    };
  };

  services.nginx.virtualHosts = {
    ${forgejoHost} = {
      enableACME = true;
      acmeRoot = null;
      onlySSL = true;
      locations."/".extraConfig = ''
        ${forgejoProxyHeaders "$remote_addr"}
        proxy_set_header X-TLS-SNI-Name $ssl_server_name;
        proxy_http_version 1.1;
        proxy_request_buffering off;
        proxy_pass http://unix:${config.services.anubis.instances.forgejo.settings.BIND};
      '';
    };
    "forgejo-router" = {
      # /run/nginx is accessible only to nginx and its group (including Anubis).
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
