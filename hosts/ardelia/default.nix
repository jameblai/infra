{ pkgs, username, ... }:
{
  # Copy the installer-generated file here before evaluating this host.
  imports = [ ./hardware-configuration.nix ];

  networking = {
    hostName = "ardelia";
    networkmanager.enable = true;
    firewall.interfaces.tailscale0.allowedTCPPorts = [ 3389 ];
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
    xserver.enable = true;
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
    gnome.gnome-remote-desktop.enable = true;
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
    ];
  };

  security.sudo.wheelNeedsPassword = true;
  system.stateVersion = "25.11";
}
