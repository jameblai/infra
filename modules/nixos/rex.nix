{ config, username, ... }:
{
  services.rex = {
    enable = true;
    # Run terminals as me rather than the module's default `rex` system account.
    user = username;
    group = "users";
    socketMode = "0600";
    # Embedded tsnet node, separate from the host's tailscaled. On first start,
    # sign it in with the link from `journalctl -u rex`.
    tailscale = {
      enable = true;
      hostname = "${config.networking.hostName}-rex";
    };
  };

  # Point local `rex` clients at the system server's socket in /run/rex.
  environment.sessionVariables.REX_RUNTIME_DIR = "/run/rex";
}
