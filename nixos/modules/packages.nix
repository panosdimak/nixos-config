{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    vim
    usbutils
    uhubctl
  ];

  fonts.packages = with pkgs; [
    # Nerd fonts
    nerd-fonts.jetbrains-mono
    nerd-fonts.martian-mono
    nerd-fonts.space-mono
    nerd-fonts.victor-mono
    nerd-fonts.geist-mono
    nerd-fonts.commit-mono
    nerd-fonts._0xproto
    nerd-fonts.adwaita-mono

    # Serif fonts
    crimson-pro
    literata
    lora
    source-serif-pro
  ];
}
