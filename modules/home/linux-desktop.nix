{ helium, pkgs, ... }:
{
  home.packages = (with pkgs; [
    ghostty
  ]) ++ [
    helium.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
