{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, rex, ... }:
    {
      nixosConfigurations.ardelia = nixpkgs.lib.nixosSystem {
        modules = [
          ./hosts/ardelia
          rex.nixosModules.default
        ];
      };
    };
}
