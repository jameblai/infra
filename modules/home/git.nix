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
      init.defaultBranch = "main";
      url."git@github.com:".insteadOf = "https://github.com/";

      # Cursor's `origin` CLI wants to write this itself, but the generated
      # config is a read-only nix store symlink, so declare it here.
      credential."https://origin.cursor.com".helper = "!$HOME/.local/bin/origin credential-helper";
    };
    ignores = [ "**/.claude/settings.local.json" ];
  };

  home.file.".config/gh/config.yml".source = ../../config/gh/config.yml;
}
