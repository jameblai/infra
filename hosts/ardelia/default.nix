{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/backup.nix
    ../../modules/media.nix
  ];

  networking = {
    hostName = "ardelia";
    networkmanager.enable = true;
  };

  time.timeZone = "Pacific/Auckland";
  sops = {
    age.keyFile = "/var/lib/sops-nix/key.txt";
    age.sshKeyPaths = [ ];
    gnupg.sshKeyPaths = [ ];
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
    graphics.enable = true;
  };

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    gc = {
      automatic = true;
      options = "--delete-older-than 14d";
    };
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
    rex = {
      enable = true;
      user = "jamesblair";
      group = "users";
      socketMode = "0600";
      tailscale = {
        enable = true;
        hostname = "ardelia-rex";
      };
    };
  };
  environment.sessionVariables.REX_RUNTIME_DIR = "/run/rex";

  users.users.jamesblair = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIDO5CzRLd9rWVVnYr8NFmH3U3BL7msNLrdKtPVSY6I2KAAAABHNzaDo= james@blair.nz"
    ];
  };

  virtualisation.libvirtd = {
    enable = true;
    onShutdown = "shutdown";
  };
  systemd.services.vm-network-filters = {
    description = "Install VM libvirt network isolation";
    wantedBy = [ "multi-user.target" ];
    after = [ "libvirtd.service" ];
    requires = [ "libvirtd.service" ];
    before = [ "libvirt-guests.service" ];
    path = [ pkgs.libvirt ];
    script = ''
      virsh --connect qemu:///system nwfilter-define ${./vm-isolation.xml}
      virsh --connect qemu:///system nwfilter-define ${../tsuzuri/network-filter.xml}
    '';
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };

  system.stateVersion = "25.11";
}
