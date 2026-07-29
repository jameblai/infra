{ config, ... }:
let
  canonical = "${config.home.homeDirectory}/.agents/skills";
in
{
  home.file = {
    ".agents/skills" = {
      source = ../../agents/skills;
      recursive = true;
    };

    ".claude/skills/herdr".source = config.lib.file.mkOutOfStoreSymlink "${canonical}/herdr";
  };
}
