{ username, ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "uninstall";
    };
    casks = [
      "1password"
      "affinity-designer"
      "affinity-photo"
      "affinity-publisher"
      "basictex"
      "chatgpt"
      "cleanshot"
      "cursor"
      "discord"
      "dropbox"
      "figma"
      "font-inter"
      "font-symbols-only-nerd-font"
      "ghostty"
      "google-chrome"
      "grok-bot"
      "helium-browser"
      "hermes-desktop"
      "kitlangton-hex"
      "lm-studio"
      "microsoft-excel"
      "microsoft-powerpoint"
      "microsoft-word"
      "notion"
      "obsidian"
      "onlyoffice"
      "raycast"
      "spotify"
      "t3-code"
      "tailscale-app"
      "wispr-flow"
      "yubico-authenticator"
      "zotero"
    ];
  };
}
