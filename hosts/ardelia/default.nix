{ pkgs, username, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/vm-network.nix
    ../../modules/nixos/media.nix
    ../../modules/nixos/tailscale-serve.nix
    ../../modules/nixos/rex.nix
  ];

  networking = {
    hostName = "ardelia";
    networkmanager.enable = true;
  };

  nixpkgs.hostPlatform = "x86_64-linux";

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_latest;
    # Drop page cache (mostly qBittorrent's) before swapping out VM and
    # process memory.
    kernel.sysctl."vm.swappiness" = 10;
  };
  hardware = {
    enableRedistributableFirmware = true;
    cpu.amd.updateMicrocode = true;
    graphics.enable = true;
  };

  virtualisation.libvirtd = {
    enable = true;
    onBoot = "start";
    onShutdown = "shutdown";
  };

  services = {
    tailscale.enable = true;
    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };
  };
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  users.users.${username}.extraGroups = [
    "libvirtd"
    "networkmanager"
  ];

  system.stateVersion = "25.11";
}
