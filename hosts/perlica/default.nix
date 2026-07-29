{ pkgs, username, ... }:
{
  imports = [
    ../../modules/darwin/system.nix
    ../../modules/darwin/homebrew.nix
  ];

  networking = {
    hostName = "perlica";
    localHostName = "perlica";
    computerName = "perlica";
  };
  system.primaryUser = username;
  users.knownUsers = [ username ];
  users.users.${username} = {
    uid = 501;
    home = "/Users/${username}";
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
  environment.shells = [ pkgs.fish ];
  system.stateVersion = 6;
  nixpkgs.hostPlatform = "aarch64-darwin";
}
