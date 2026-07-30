{ pkgs, ... }:
{
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting
      ${pkgs.fzf}/bin/fzf --fish | source
    '';
    functions = {
      history = "builtin history --show-time='%F %T '";
      backup = "cp -R $argv[1] $argv[1].bak";
      rebuild = "$HOME/dotfiles/scripts/bootstrap.sh";
    };
  };
  xdg.configFile."fish/conf.d/vite-plus.fish".text = ''
    test -f "$HOME/.vite-plus/env.fish"; and source "$HOME/.vite-plus/env.fish"
  '';
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
