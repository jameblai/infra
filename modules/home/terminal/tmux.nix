{ lib, pkgs, ... }:
{
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    plugins = [
      {
        plugin = pkgs.tmuxPlugins.resurrect;
        extraConfig = ''
          set -g @resurrect-capture-pane-contents 'on'
          set -g @resurrect-strategy-nvim 'session'
        '';
      }
      {
        plugin = pkgs.tmuxPlugins.continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '15'
        '';
      }
    ];
  };

  xdg.configFile = {
    "tmux/tmux.conf".text = lib.mkOrder 750 (builtins.readFile ../../../config/tmux/tmux.conf);
    "tmux/scripts" = {
      source = ../../../config/tmux/scripts;
      recursive = true;
    };
  };
}
