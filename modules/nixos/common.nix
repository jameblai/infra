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
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIADPkvYyRBKYzQagvBoqxOSCGlcSSZI5TwG7IpvSc+NC james@blair.nz"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKJ2FHf2aoh9b6yODU9ILAMk/ioGgSEuPqNO8ex8APyT james@DESKTOP-DIIGV8F"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
}
