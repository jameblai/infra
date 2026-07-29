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
      rebuild = "sudo darwin-rebuild switch --flake $HOME/dotfiles#perlica";
    };
  };
  xdg.configFile."fish/conf.d/vite-plus.fish".text = ''
    source "$HOME/.vite-plus/env.fish"
  '';
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };
}
