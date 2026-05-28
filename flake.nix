{
  description = "nix-rpi: custom NixOS image for Raspberry Pi";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  };

  outputs = { self, nixpkgs, ... }:
    let
      system = "aarch64-linux";
    in {
      nixosConfigurations.nix-rpi = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          "${nixpkgs}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"
          ./configuration.nix
        ];
      };

      packages.${system}.sd-image =
        self.nixosConfigurations.nix-rpi.config.system.build.sdImage;

      packages.${system}.default = self.packages.${system}.sd-image;

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixpkgs-fmt;
    };
}
