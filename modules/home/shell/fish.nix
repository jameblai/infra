{ pkgs, ... }:
{
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting
      ${pkgs.fzf}/bin/fzf --fish | source
    '';
    shellAliases = {
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";
      c = "clear";
      h = "history";
      cc = "claude";
      cx = "codex";
      oc = "opencode";
      g = "git";
      gs = "git status --short";
      gst = "git status";
      gl = "git log --oneline --graph --decorate --all";
      gb = "git branch";
      gba = "git branch --all";
      ga = "git add";
      gaa = "git add --all";
      gap = "git add --patch";
      gcm = "git commit -m";
      gd = "git diff";
      gds = "git diff --staged";
      gps = "git push";
      gpsu = "git push --set-upstream origin HEAD";
      gpl = "git pull --rebase";
      gf = "git fetch --all --prune";
      gsw = "git switch";
      gswc = "git switch -c";
      gco = "git checkout";
      gr = "git restore";
      grs = "git restore --staged";
      gstash = "git stash";
      gpop = "git stash pop";
      gsl = "git stash list";
      ls = "eza -al --color=always --group-directories-first --icons";
      la = "eza -a --color=always --group-directories-first --icons";
      ll = "eza -l --color=always --group-directories-first --icons";
      lt = "eza -aT --color=always --group-directories-first --icons";
      py = "python3";
    };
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
