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
      "chatgpt"
      "claude-code"
      "cleanshot"
      "codex"
      "cursor"
      "discord"
      "dropbox"
      "figma"
      "font-inter"
      "font-symbols-only-nerd-font"
      "ghostty"
      "google-chrome"
      "grok-build"
      "grok-bot"
      "helium-browser"
      "hermes-desktop"
      "kitlangton-hex"
      "lm-studio"
      "microsoft-excel"
      "microsoft-powerpoint"
      "microsoft-word"
      "muse-code"
      "notion"
      "obsidian"
      "onlyoffice"
      "raycast"
      "spotify"
      "tailscale-app"
      "wispr-flow"
      "yubico-authenticator"
      "zotero"
    ];
  };
}
