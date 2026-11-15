# Links every file under home/<package>/ into $HOME, the same way
# `stow --no-folding` does in scripts/install.sh. Links point at the live
# checkout in ~/dotfiles, so edits apply without a rebuild.
{ config, lib, pkgs, ... }:
let
  packagesRoot = ../../home;
  checkout = "${config.home.homeDirectory}/dotfiles/home";

  filesUnder =
    dir:
    lib.concatLists (
      lib.mapAttrsToList (
        name: type:
        if type == "directory" then
          map (path: "${name}/${path}") (filesUnder (dir + "/${name}"))
        else
          [ name ]
      ) (builtins.readDir dir)
    );

  linksFor =
    package:
    map (path: {
      name = path;
      value.source = config.lib.file.mkOutOfStoreSymlink "${checkout}/${package}/${path}";
    }) (filesUnder (packagesRoot + "/${package}"));
in
{
  home.file = builtins.listToAttrs (
    lib.concatMap linksFor (builtins.attrNames (builtins.readDir packagesRoot))
  );

  home.packages = with pkgs; [
    fzf
    git
    neovim
    starship
    tmux
    zoxide
    # Neovim language servers that mason can't build on NixOS.
    basedpyright
    jdt-language-server
  ];
}
