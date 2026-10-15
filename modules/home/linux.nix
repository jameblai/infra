{ pkgs, username, ... }:
{
  home.packages = with pkgs; [
    claude-code
    codex
    gcc
    gnumake
    grok-build
    opencode
    pi-coding-agent
    wl-clipboard
  ];
}
