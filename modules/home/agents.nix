{ config, ... }:
let
  agentSkillsSource = ../../skills;
  agentSkillDirectoryNames = builtins.attrNames (
    builtins.filterAttrs (_: fileType: fileType == "directory") (
      builtins.readDir agentSkillsSource
    )
  );
  agentSkillDirectoryLinks = builtins.listToAttrs (
    builtins.map (skillName: {
      name = ".agents/skills/${skillName}";
      value.source = agentSkillsSource + "/${skillName}";
    }) agentSkillDirectoryNames
  );
in
{
  # Codex follows symlinked skill directories but ignores symlinked SKILL.md files.
  home.file = agentSkillDirectoryLinks // {
    ".claude/skills" = {
      source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/dotfiles/skills";
      force = true;
    };

    ".config/herdr/config.toml".source = ../../config/herdr/config.toml;
    ".config/mcp/mcp.json".source = ../../config/mcp/mcp.json;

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
