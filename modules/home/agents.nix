{ config, ... }:
{
  home.file = {
    ".agents/skills" = {
      source = ../../.agents/skills;
      recursive = true;
    };

    ".claude/skills" = {
      source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/.agents/skills";
      force = true;
    };

    ".config/herdr/config.toml".source = ../../config/herdr/config.toml;

    ".pi/agent/settings.json".source = ../../.pi/agent/settings.json;
    ".pi/agent/extensions/herdr-agent-state.ts".source =
      ../../.pi/agent/extensions/herdr-agent-state.ts;
    ".pi/agent/extensions/web-tools" = {
      source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/dotfiles/.pi/agent/extensions/web-tools";
      force = true;
    };
  };
}
