{ pkgs, username, ... }:
{
  imports = [
    ./git.nix
    ./agents.nix
    ./shell/fish.nix
    ./shell/starship.nix
    ./terminal/ghostty.nix
    ./terminal/tmux.nix
    ./editors/neovim.nix
    ./apps/zed.nix
  ];

  home = {
    username = username;
    homeDirectory = "/Users/${username}";
    stateVersion = "24.11";
    packages = with pkgs; [
      bat btop cloc cmake eza fd ffmpeg fzf gh imagemagick jq
      pandoc poppler python3 ripgrep tokei tree-sitter uv zoxide
    ];
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      PAGER = "less";
      ANDROID_HOME = "$HOME/Library/Android/sdk";
    };
    sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.lmstudio/bin"
      "$HOME/.opencode/bin"
      "$HOME/Library/pnpm"
      "$HOME/Library/Android/sdk/emulator"
      "$HOME/Library/Android/sdk/platform-tools"
    ];
  };

  programs.home-manager.enable = true;
}
