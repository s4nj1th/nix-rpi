{ pkgs, ... }:
{
  boot.kernelPackages = pkgs.linuxKernel.packages.linux_rpi4;

  sdImage.compressImage = false;
  sdImage.imageName = "nix-rpi.img";
}
