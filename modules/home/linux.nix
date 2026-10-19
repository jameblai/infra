{ pkgs, username, ... }:
{
  home.packages = with pkgs; [
    gcc
    gnumake
    wl-clipboard
  ];
}
