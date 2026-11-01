{ username, ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "uninstall";
    };
    taps = [
      "anomalyco/tap"
      "growlyx/tap"
    ];
    brews = [
      "growlyx/tap/tailmux"
    ];
    casks = [
      "1password"
      "anomalyco/tap/hex"
      "affinity-designer"
      "affinity-photo"
      "affinity-publisher"
      "basictex"
      "betterdisplay"
      "cleanshot"
      "cursor"
      "discord"
      "dropbox"
      "figma"
      "font-inter"
      "font-symbols-only-nerd-font"
      "getoutline"
      "ghostty"
      "google-chrome"
      "granola"
      "grok-bot"
      "helium-browser"
      "lm-studio"
      "microsoft-excel"
      "microsoft-powerpoint"
      "microsoft-word"
      "notion"
      "obsidian"
      "raycast"
      "spotify"
      "t3-code"
      "tailscale-app"
      "yubico-authenticator"
      "zotero"
    ];
  };
}
