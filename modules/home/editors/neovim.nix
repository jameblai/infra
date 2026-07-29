{ ... }:
{
  programs.neovim = { enable = true; defaultEditor = true; viAlias = true; vimAlias = true; };
  xdg.configFile."nvim/init.lua".source = ../../../config/nvim/init.lua;
  xdg.configFile."nvim/lazy-lock.json".source = ../../../config/nvim/lazy-lock.json;
}
