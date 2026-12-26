{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/arr.nix
    ../../modules/backup.nix
    ../../modules/executor.nix
    ../../modules/forgejo.nix
    ../../modules/jellyfin.nix
    ../../modules/media.nix
    ../../modules/pocket-id.nix
    ../../modules/public-ingress.nix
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
    secrets.root-password = {
      sopsFile = ../../secrets/users.yaml;
      key = "root";
      neededForUsers = true;
    };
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
  # Swap here before the disk when VM memory peaks overlap.
  zramSwap = {
    enable = true;
    memoryPercent = 25;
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
    tailscale = {
      enable = true;
      openFirewall = true;
      extraSetFlags = [ "--ssh" ];
    };
    rex = {
      enable = true;
      user = "jamesblair";
      group = "users";
      socketMode = "0600";
      # Tagged tag:rex, which belongs to no account, so Rex lets in whoever the tailnet policy
      # allows: James's laptop and phone.
      tailscale = {
        enable = true;
        hostname = "ardelia-rex";
        allowTailnetMembers = true;
        advertiseTags = [ "tag:rex" ];
      };
    };
  };
  environment.sessionVariables.REX_RUNTIME_DIR = "/run/rex";

  users = {
    mutableUsers = false;
    users.root.hashedPasswordFile = config.sops.secrets.root-password.path;
    users.jamesblair.isNormalUser = true;
  };

  environment.systemPackages = [
    pkgs.virt-manager
    pkgs.cloud-utils
    pkgs.jq
  ];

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
      virsh --connect qemu:///system nwfilter-define ${../kyoko/network-filter.xml}
    '';
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };

  system.stateVersion = "25.11";
}
