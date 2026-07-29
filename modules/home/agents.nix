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

    # Pi and Claude do not consistently discover ~/.agents/skills natively.
    # Link only the curated skill names, leaving their parent/runtime dirs intact.
    ".pi/agent/skills/herdr".source = config.lib.file.mkOutOfStoreSymlink "${canonical}/herdr";
    ".claude/skills/herdr".source = config.lib.file.mkOutOfStoreSymlink "${canonical}/herdr";
    # Do not link ~/.codex/skills: Codex owns its .system subtree.
  };
}
