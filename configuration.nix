{ ... }:
{
  imports = [
    ./modules/default.nix
    ./hosts/rpi4.nix
  ];

  networking.hostName = "nix-rpi";

  time.timeZone = "UTC";
  i18n.defaultLocale = "en_US.UTF-8";

  system.stateVersion = "24.11";
}
