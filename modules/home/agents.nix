{ config, pkgs, llmAgents, ... }:
let
  agentSkillsSource = ../../skills;
  agentSkillDirectoryNames = builtins.attrNames (
    builtins.filterAttrs (_: fileType: fileType == "directory") (
      builtins.readDir agentSkillsSource
    )
  );
  claudeSettingsOverlay = ../../config/claude/settings.json;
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
  };

  # Claude Code rewrites ~/.claude/settings.json (theme, herdr hooks), so merge
  # the tracked keys in instead of symlinking. permissions.deny is unioned.
  home.activation.mergeClaudeSettings = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    claudeSettings="$HOME/.claude/settings.json"
    current='{}'
    [ -s "$claudeSettings" ] && current="$(cat "$claudeSettings")"
    merged="$(${pkgs.jq}/bin/jq -s '
      . as [$current, $tracked]
      | ($current * $tracked)
      | .permissions.deny = (($current.permissions.deny // []) + $tracked.permissions.deny | unique)
    ' <(printf '%s' "$current") ${claudeSettingsOverlay})"
    if [ "$merged" != "$current" ]; then
      run mkdir -p "$HOME/.claude"
      run ${pkgs.coreutils}/bin/install -m 600 /dev/stdin "$claudeSettings" <<< "$merged"
    fi
  '';
}
