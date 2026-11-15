{ config, pkgs, username, platformHomeModules ? [ ], ... }:
{
  imports = [
    ./agents.nix
    ./dotfiles.nix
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
        gh
        hunk
        imagemagick
        jq
        nodejs
        pandoc
        poppler-utils
        python3
        ripgrep
        tokei
        tree-sitter
        uv
      ])
      ++ [ config.programs.home-manager.package ];
  };

  programs.home-manager.enable = true;
}
