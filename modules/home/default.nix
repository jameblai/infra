{ config, pkgs, username, platformHomeModules ? [ ], ... }:
{
  imports = [
    ./git.nix
    ./agents.nix
    ./shell/fish.nix
    ./shell/starship.nix
    ./terminal/ghostty.nix
    ./terminal/tmux.nix
    ./editors/neovim.nix
  ] ++ platformHomeModules;

  home = {
    inherit username;
    homeDirectory = if pkgs.stdenv.isDarwin then "/Users/${username}" else "/home/${username}";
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
        jdk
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
    } // pkgs.lib.optionalAttrs pkgs.stdenv.isDarwin {
      ANDROID_HOME = "$HOME/Library/Android/sdk";
      PNPM_HOME = "$HOME/Library/pnpm";
    };
    sessionPath = [
      "$HOME/.bun/bin"
      "$HOME/.cargo/bin"
      "$HOME/.local/bin"
    ] ++ pkgs.lib.optionals pkgs.stdenv.isDarwin [
      "/opt/homebrew/bin"
      "/opt/homebrew/sbin"
      "$HOME/.lmstudio/bin"
      "$HOME/Library/pnpm/bin"
      "/Applications/Ghostty.app/Contents/MacOS"
      "$HOME/Library/Android/sdk/emulator"
      "$HOME/Library/Android/sdk/platform-tools"
    ];
  };

  programs.home-manager.enable = true;
}
