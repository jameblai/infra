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
      {
        name = "ampcode/tap";
        trusted = true;
      }
      {
        name = "muxinc/tap";
        trusted = true;
      }
      {
        name = "nikitabobko/tap";
        trusted = true;
      }
    ];
    brews = [
      "ampcode/tap/ampcode"
      {
        name = "cliproxyapi";
        restart_service = "changed";
      }
      "cocoapods"
      "colima"
      "docker"
      "docker-buildx"
      "docker-compose"
      "forgejo-cli"
      "muxinc/tap/mux"
      "opencode"
      "pi-coding-agent"
      "railway"
      "vercel"
      "vite-plus"
      "watchman"
    ];
    casks = [
      "1password"
      "aerospace"
      "affinity-designer"
      "affinity-photo"
      "affinity-publisher"
      "android-studio"
      "aside"
      "basictex"
      "cap"
      "chatgpt"
      "claude-code@latest"
      "cleanshot"
      "codex"
      "codex-app"
      "codexbar"
      "conductor"
      "cursor"
      "cursor-cli"
      "discord"
      "dropbox"
      "figma"
      "floorp"
      "font-inter"
      "font-symbols-only-nerd-font"
      "fork"
      "ghostty"
      "helium-browser"
      "jetbrains-toolbox"
      "jump-desktop"
      "kitlangton-hex"
      "linear"
      "lm-studio"
      "microsoft-excel"
      "microsoft-powerpoint"
      "microsoft-word"
      "mullvad-vpn"
      "notion"
      "obsidian"
      "onlyoffice"
      "paper-design"
      "prismlauncher"
      "protonvpn"
      "raycast"
      "roblox"
      "sf-symbols"
      "spotify"
      "steam"
      "t3-code"
      "tailscale-app"
      "thebrowsercompany-dia"
      "visual-studio-code"
      "wispr-flow"
      "zen"
      "zotero"
    ];
  };

  system.activationScripts.postActivation.text = ''
    echo >&2 "Configuring Vite+..."
    sudo --user=${username} --set-home /opt/homebrew/bin/vp env setup --refresh
    sudo --user=${username} --set-home /opt/homebrew/bin/vp env on
  '';
}
