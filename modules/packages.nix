{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    cargo
    git
    htop
    python3
    rustc
    tmux
    vim
    wget
  ];
}
