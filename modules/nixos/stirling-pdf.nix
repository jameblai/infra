let
  port = 28321;
in
{
  services.stirling-pdf = {
    enable = true;
    environment = {
      # Loopback only; Tailscale Serve fronts it with TLS.
      SERVER_HOST = "127.0.0.1";
      SERVER_ADDRESS = "127.0.0.1";
      SERVER_PORT = port;
      SYSTEM_ENABLEANALYTICS = false;
      # Seeds admin/stirling on first start only, then forces a password
      # change at first login. Users live in /var/lib/stirling-pdf.
      SECURITY_ENABLELOGIN = true;
    };
  };

  blair.tailscaleServe.backends.stirling = port;
}
