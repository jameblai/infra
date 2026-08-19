{ pkgs, username, ... }:
{
  home.packages = with pkgs; [
    claude-code
    codex
    gcc
    gnumake
    opencode
    pi-coding-agent
    wl-clipboard
  ];
}
