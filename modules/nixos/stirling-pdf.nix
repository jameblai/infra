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
    };
  };

  blair.tailscaleServe.backends.stirling = port;
}
