{
  # Boundary: portable CLI tools belong in Nix/Home Manager. Homebrew is for
  # macOS app bundles, fonts, and documented vendor-only exceptions.
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none"; # Non-destructive until the complete inventory is reviewed.
    };
    brews = [ ];
    casks = [
      "ghostty"
      "orbstack"
      "raycast"
      "zed"
    ];
  };
}
