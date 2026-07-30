{ helium, pkgs, ... }:
let
  t3code = pkgs.writeShellScriptBin "t3" ''
    exec ${pkgs.nodejs}/bin/npx --yes t3@latest "$@"
  '';
  t3codeServicePath = pkgs.lib.makeBinPath (with pkgs; [
    nodejs
    codex
    claude-code
    cursor-cli
    opencode
    git
    gh
  ]);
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
    wl-clipboard
  ]) ++ [
    helium.packages.${pkgs.stdenv.hostPlatform.system}.default
    t3code
  ];

  # Vite+ is an upstream-managed install. Keep its binaries available after
  # running the documented one-time installer.
  home.sessionPath = [ "$HOME/.vite-plus/bin" ];

  # T3 Connect owns and updates the user service installed by `t3 service`.
  # Keep its Nix-provided agent CLIs available at boot.
  home.file.".config/systemd/user/t3code.service.d/10-nix.conf".text = ''
    [Service]
    Environment="PATH=${t3codeServicePath}"
  '';
}
