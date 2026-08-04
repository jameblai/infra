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
  xdg.configFile."fish/conf.d/share.fish".text = ''
    function share
      if test (count $argv) -ne 1; or not test -f "$argv[1]"
        echo "Usage: share <file>" >&2
        return 1
      end

      if not set -q SHARE_SECRET
        echo "SHARE_SECRET is not set" >&2
        return 1
      end

      set -l file "$argv[1]"
      set -l name (string escape --style=url (path basename "$file"))
      curl --fail-with-body \
        --request POST \
        --header "Share-Secret: $SHARE_SECRET" \
        --header "Share-Filename: $name" \
        --data-binary "@$file" \
        https://share.blair.nz/
    end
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
