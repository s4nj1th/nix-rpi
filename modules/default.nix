{ ... }:
{
  imports = [
    ./boot.nix
    ./networking.nix
    ./services.nix
    ./security.nix
    ./packages.nix
  ];
}
