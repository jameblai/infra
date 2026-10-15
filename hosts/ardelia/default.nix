{ pkgs, username, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/media.nix
    ../../modules/nixos/openspeedtest.nix
    ../../modules/nixos/tailscale-serve.nix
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

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 445 ];

  services = {
    tailscale.enable = true;
    samba = {
      enable = true;
      openFirewall = false;
      settings = {
        global = {
          "server min protocol" = "SMB3_00";
          "smb encrypt" = "required";
          "map to guest" = "Never";
        };
        data = {
          path = "/srv/media/data";
          "read only" = "no";
          "valid users" = username;
          "force group" = "media";
          "create mask" = "0664";
          "directory mask" = "2775";
        };
      };
    };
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
