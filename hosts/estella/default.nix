{ username, ... }:
{
  imports = [
    ../../modules/nixos/common.nix
  ];

  # WSL supplies the root filesystem and boot process, so there is no
  # hardware-configuration.nix and no bootloader to configure.
  wsl = {
    enable = true;
    defaultUser = username;
    # The Windows PATH is ~40 entries on a 9p mount; it slows shell
    # completions and lets Windows binaries shadow the Nix ones.
    wslConf.interop.appendWindowsPath = false;
  };

  # wsl.wslConf.network.hostname follows this.
  networking.hostName = "estella";

  nixpkgs.hostPlatform = "x86_64-linux";

  system.stateVersion = "26.05";
}
