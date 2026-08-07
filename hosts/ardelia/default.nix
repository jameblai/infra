{ pkgs, username, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/media.nix
    ../../modules/nixos/stirling-pdf.nix
    ../../modules/nixos/tailscale-serve.nix
  ];

  networking = {
    hostName = "ardelia";
    networkmanager.enable = true;
  };

  nixpkgs = {
    hostPlatform = "x86_64-linux";
    config.allowUnfree = true;
  };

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
  programs = {
    fish.enable = true;
    nix-ld.enable = true;
  };
  environment = {
    shells = [ pkgs.fish ];
  };

  users.users.${username} = {
    isNormalUser = true;
    description = "James Blair";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIADPkvYyRBKYzQagvBoqxOSCGlcSSZI5TwG7IpvSc+NC james@blair.nz"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKJ2FHf2aoh9b6yODU9ILAMk/ioGgSEuPqNO8ex8APyT james@DESKTOP-DIIGV8F"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
  system.stateVersion = "25.11";
}
