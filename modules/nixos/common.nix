{ pkgs, username, ... }:
{
  nixpkgs.config.allowUnfree = true;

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
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      # perlica (Apple Silicon macOS)
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIADPkvYyRBKYzQagvBoqxOSCGlcSSZI5TwG7IpvSc+NC"
      # estella (x86-64 NixOS on WSL2)
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHSosGFxdBXQPF9VZ/j19jssOdrwSFtP+hD79CtJIzrh"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
}
