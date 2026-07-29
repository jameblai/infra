{ ... }:
{
  home.file = {
    ".agents/skills" = {
      source = ../../.agents/skills;
      recursive = true;
    };

    ".pi" = {
      source = ../../.pi;
      recursive = true;
    };

    ".claude" = {
      source = ../../.claude;
      recursive = true;
    };
  };
}
