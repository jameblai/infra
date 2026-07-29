{
  # Determinate Nix manages the Nix daemon/installation itself. Disable
  # nix-darwin's native Nix management so activation does not abort.
  nix.enable = false;

  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      AppleShowAllExtensions = true;
    };
    finder = {
      AppleShowAllFiles = true;
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv";
      FXEnableExtensionChangeWarning = false;
      ShowPathbar = true;
      ShowStatusBar = true;
    };
    dock = {
      autohide = true;
      show-recents = false;
      tilesize = 42;
    };
  };
}
