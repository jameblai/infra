{
  pkgs,
  username,
  ...
}:
{
  nixpkgs.config.allowUnfree = true;

  programs = {
    fish = {
      enable = true;
      interactiveShellInit = "set -g fish_greeting";
    };
    starship.enable = true;
    tmux = {
      enable = true;
      shortcut = "a";
      terminal = "tmux-256color";
      extraConfig = ''
        set -g mouse on
        set -g base-index 1
        setw -g pane-base-index 1
        set -g renumber-windows on
        set -g status-keys emacs
        setw -g clock-mode-style 12
      '';
    };
    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
    git = {
      enable = true;
      config.user = {
        name = "James Blair";
        email = "james@blair.nz";
      };
    };
  };

  environment = {
    shells = [ pkgs.fish ];
    systemPackages = with pkgs; [
      btop
      ripgrep
      jq
      fd
    ];
  };

  users.users.${username} = {
    isNormalUser = true;
    description = "James Blair";
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBIDI1K+yns/mo4n9MX3/tTDW5Vhvpo9+gs9gvA698jQ7UswoVua6F3kdR5zf/Y7qK/CnTnboxzjuIufOETP1Y9c= james@blair.nz"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
}
