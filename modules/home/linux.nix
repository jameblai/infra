{ helium, pkgs, username, ... }:
let
  t3code = pkgs.writeShellScriptBin "t3" ''
    exec ${pkgs.nodejs}/bin/npx --yes t3@latest "$@"
  '';
in
{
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
    railway
    wl-clipboard
  ]) ++ [
    helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    t3code
  ];

  # Vite+ is an upstream-managed install. Keep its binaries available after
  # running the documented one-time installer.
  home.sessionPath = [ "$HOME/.vite-plus/bin" ];

  # T3 Connect owns and updates the user service installed by `t3 service`.
  # Point it at the whole user + system profile rather than an enumerated
  # package list, so everything in home.packages is available at boot.
  home.file.".config/systemd/user/t3code.service.d/10-nix.conf".text = ''
    [Service]
    Environment="PATH=/etc/profiles/per-user/${username}/bin:%h/.local/bin:%h/.cargo/bin:/run/wrappers/bin:/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin"
    Environment="SHELL=${pkgs.bashInteractive}/bin/bash"
  '';
}
