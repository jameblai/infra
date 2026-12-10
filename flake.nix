{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      rex,
      sops-nix,
      ...
    }:
    {
      nixosConfigurations.ardelia = nixpkgs.lib.nixosSystem {
        modules = [
          ./hosts/ardelia
          rex.nixosModules.default
          sops-nix.nixosModules.sops
        ];
      };
    };
}
