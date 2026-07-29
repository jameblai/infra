{ config, pkgs, username, ... }:
{
  imports = [
    ./git.nix
    ./agents.nix
    ./shell/fish.nix
    ./shell/starship.nix
    ./terminal/ghostty.nix
    ./terminal/tmux.nix
    ./editors/neovim.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/Users/${username}";
    stateVersion = "24.11";
    packages =
      (with pkgs; [
        bat
        btop
        bun
        cloc
        cmake
        eza
        fastfetch
        fd
        ffmpeg
        fzf
        gh
        herdr
        hunk
        imagemagick
        jq
        nodejs
        pandoc
        poppler
        python3
        ripgrep
        stripe-cli
        tokei
        tree-sitter
        uv
      ])
      ++ [
        config.programs.home-manager.package
      ];
    sessionVariables = {
      PAGER = "less";
      ANDROID_HOME = "$HOME/Library/Android/sdk";
      PNPM_HOME = "$HOME/Library/pnpm";
    };
    sessionPath = [
      "/opt/homebrew/bin"
      "/opt/homebrew/sbin"
      "$HOME/.cargo/bin"
      "$HOME/.local/bin"
      "$HOME/.lmstudio/bin"
      "$HOME/Library/pnpm/bin"
      "/Applications/Ghostty.app/Contents/MacOS"
      "$HOME/Library/Android/sdk/emulator"
      "$HOME/Library/Android/sdk/platform-tools"
    ];
  };

  programs.home-manager.enable = true;
}
