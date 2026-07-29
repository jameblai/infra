{ pkgs, ... }:
{
  programs.tmux = { enable = true; terminal = "tmux-256color"; };
  xdg.configFile."tmux/tmux.conf".source = ../../../config/tmux/tmux.conf;
  xdg.configFile."tmux/scripts" = { source = ../../../config/tmux/scripts; recursive = true; };
}
