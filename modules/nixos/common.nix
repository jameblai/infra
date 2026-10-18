{
  options,
  pkgs,
  username,
  ...
}:
{
  nixpkgs.config.allowUnfree = true;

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
      # estella
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHSosGFxdBXQPF9VZ/j19jssOdrwSFtP+hD79CtJIzrh"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
}
