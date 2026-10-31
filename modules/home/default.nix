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
    homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${username}" else "/home/${username}";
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
        poppler-utils
        python3
        ripgrep
        stripe-cli
        tokei
        tree-sitter
        uv
      ])
      ++ [
        (pkgs.texliveSmall.withPackages (ps: with ps; [
          circuitikz
          tcolorbox
          environ
          trimspaces
          etoolbox
          booktabs
          enumitem
          fancyhdr
          microtype
          geometry
          amsmath
          tools
          xcolor
          pgf
          colortbl
          pdfcol
        ]))
        config.programs.home-manager.package
      ];
    sessionVariables = {
      PAGER = "less";
    } // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      PNPM_HOME = "$HOME/Library/pnpm";
    };
    sessionPath = [
      "$HOME/.bun/bin"
      "$HOME/.cargo/bin"
      "$HOME/.local/bin"
    ] ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      "/opt/homebrew/bin"
      "/opt/homebrew/sbin"
      "$HOME/.lmstudio/bin"
      "$HOME/Library/pnpm/bin"
      "/Applications/Ghostty.app/Contents/MacOS"
    ];
  };

  # GitCafe CLI (`cafe`) is only distributed as a Bun global package.
  home.activation.installGitcafeCli = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -x "$HOME/.bun/bin/cafe" ]; then
      run ${pkgs.bun}/bin/bun install -g @gitcafe/cli
    fi
  '';

  programs.home-manager.enable = true;
}
