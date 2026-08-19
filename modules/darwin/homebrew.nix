{ username, ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "uninstall";
    };
    brews = [
      "opencode"
      "pi-coding-agent"
    ];
    casks = [
      "1password"
      "affinity-designer"
      "affinity-photo"
      "affinity-publisher"
      "basictex"
      "claude-code@latest"
      "cleanshot"
      "codex"
      "cursor-cli"
      "discord"
      "dropbox"
      "figma"
      "font-inter"
      "font-symbols-only-nerd-font"
      "ghostty"
      "google-chrome"
      "hermes-desktop"
      "kitlangton-hex"
      "lm-studio"
      "microsoft-excel"
      "microsoft-powerpoint"
      "microsoft-word"
      "notion"
      "onlyoffice"
      "raycast"
      "spotify"
      "tailscale-app"
      "visual-studio-code"
      "zotero"
    ];
  };
}
