{
  description = "James Blair's NixOS configuration for ardelia";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      determinate,
      nixpkgs,
      rex,
      ...
    }:
    {
      nixosConfigurations.ardelia = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs.username = "jamesblair";
        modules = [
          ./hosts/ardelia
          determinate.nixosModules.default
          rex.nixosModules.default
        ];
      };
    };
}
