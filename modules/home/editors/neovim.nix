{ config, pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withPython3 = false;
    withRuby = false;
    # jdtls ships its own JDK 21 runtime; mason's build fails to link on NixOS
    extraPackages = with pkgs; [
      basedpyright
      jdt-language-server
    ];
  };
  xdg.configFile = {
    "nvim/init.lua".source = ../../../config/nvim/init.lua;
    "nvim/lazy-lock.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/nvim/lazy-lock.json";
  };
}
