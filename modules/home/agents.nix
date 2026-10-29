{ config, llmAgents, ... }:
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
  home.packages = with llmAgents; [
    claude-code
    codex
    grok
    muse-code
    opencode2
  ];

  # Codex follows symlinked skill directories but ignores symlinked SKILL.md files.
  home.file = agentSkillDirectoryLinks // {
    ".claude/skills" = {
      source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/dotfiles/skills";
      force = true;
    };

    ".config/herdr/config.toml".source = ../../config/herdr/config.toml;
    ".config/mcp/mcp.json".source = ../../config/mcp/mcp.json;
  };
}
