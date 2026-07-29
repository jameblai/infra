{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "James Blair";
        email = "james@blair.nz";
        signingKey = "~/.ssh/id_ed25519.pub";
      };
      gpg.format = "ssh";
      commit.gpgSign = true;
      tag.gpgSign = true;
      url."git@github.com:".insteadOf = "https://github.com/";
      core.excludesFile = "~/.config/git/ignore";
    };
  };
  xdg.configFile."git/ignore".text = "**/.claude/settings.local.json\n";
}
