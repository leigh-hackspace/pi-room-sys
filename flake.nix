{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";
    nix-software-center = {
      url = "github:snowfallorg/nix-software-center";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-software-center,
    }:

    let
      nfsServer = "10.3.1.32"; # DNS is too slow so use IP address
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
        };
      };
    in
    {
      nixosConfigurations = {
        pi-room-sys = nixpkgs.lib.nixosSystem {
          inherit system pkgs;
          modules = [
            ./configuration.nix
            ((import ./netboot.nix) { inherit nfsServer; })
            {
              environment.systemPackages = [ nix-software-center.packages.${system}.nix-software-center ];
            }
          ];
        };
      };

      resources = {
        leigh-logo = "${./leigh-logo.png}";
      };
    };
}
