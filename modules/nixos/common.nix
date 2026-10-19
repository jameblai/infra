{
  options,
  pkgs,
  username,
  ...
}:
{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  programs = {
    fish.enable = true;
    nix-ld = {
      enable = true;
      # Libraries for T3 Code's headless Chrome (chrome-headless-shell).
      libraries =
        options.programs.nix-ld.libraries.default
        ++ (with pkgs; [
          alsa-lib
          at-spi2-core
          dbus
          expat
          glib
          libgbm
          libx11
          libxcb
          libxcomposite
          libxdamage
          libxext
          libxfixes
          libxkbcommon
          libxrandr
          nspr
          nss
        ]);
    };
  };

  environment = {
    shells = [ pkgs.fish ];
  };

  users.users.${username} = {
    isNormalUser = true;
    description = "James Blair";
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      # perlica
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIADPkvYyRBKYzQagvBoqxOSCGlcSSZI5TwG7IpvSc+NC"
      # ardelia
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILFqvkt2os075p7WOId2M8i0RCEhfX5IGSGFGOW452tB"
      # estella
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHSosGFxdBXQPF9VZ/j19jssOdrwSFtP+hD79CtJIzrh"
      # DESKTOP-DIIGV8F
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKJ2FHf2aoh9b6yODU9ILAMk/ioGgSEuPqNO8ex8APyT"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
}
