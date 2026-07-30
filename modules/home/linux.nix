{ helium, pkgs, t3code, ... }:
{
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  home.packages = (with pkgs; [
    amp-cli
    claude-code
    codex
    cursor-cli
    forgejo-cli
    gcc
    ghostty
    gnumake
    opencode
    pi-coding-agent
    wl-clipboard
  ]) ++ [
    helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    t3code.packages.${pkgs.stdenv.hostPlatform.system}.t3-code
  ];

  # Vite+ is an upstream-managed install. Keep its binaries available after
  # running the documented one-time installer.
  home.sessionPath = [ "$HOME/.vite-plus/bin" ];
}
