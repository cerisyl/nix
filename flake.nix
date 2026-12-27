{
  description = "ceri's nix";

  inputs = {
    # main repos
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    # extra programs + home-manager
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # extra programs
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    craftapps = {
      url = "github:olafkfreund/nix-craftapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zmod = {
      url = "github:zarzob/Simply-Love-SM5/itgmania-release";
      flake = false;
    };
    datum = {
      url = "github:mangoafterdawn/Datum-ITGm";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, sops-nix, craftapps, zmod, datum, ... }@inputs:
  let
    system = "x86_64-linux";
    defHost = myHostname: let
      pkgsUnstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
      pkgsGit = { inherit zmod datum craftapps; };
      libutils = import ./nixos/utils.nix { inherit (nixpkgs) lib; };
    in nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit inputs system libutils pkgsUnstable pkgsGit myHostname;
      };
      modules = [
        ./nixos/hosts/${myHostname}/configuration.nix
        inputs.home-manager.nixosModules.home-manager
        inputs.sops-nix.nixosModules.sops
        {
          home-manager.sharedModules = [ 
            inputs.nixcord.homeModules.nixcord
            inputs.craftapps.homeManagerModules.default
            inputs.sops-nix.homeManagerModules.sops
          ];
          system.configurationRevision = self.rev or null;
          system.nixos.label =
            if (self.sourceInfo ? lastModifiedDate) && (self.sourceInfo ? shortRev)
            then "${self.sourceInfo.shortRev}"
            else "${self.sourceInfo.lastModifiedDate}-dirty";
        }
      ];
    };
  in {
    nixosConfigurations = {
      lux     = defHost "lux";
      nova    = defHost "nova";
      astore  = defHost "astore";
      medea   = defHost "medea";
      vm      = defHost "vm";
      engrit  = defHost "engrit";
    };
  };
}
