{pkgs, ...}: {
  # Hyprland comes from nixpkgs rather than upstream's flake: the flake's own
  # release builds aren't reliably on hyprland.cachix.org (v0.56.2 wasn't), and
  # compiling the compositor from source is painful on the laptop.
  programs.hyprland.enable = true;

  environment.systemPackages = with pkgs; [
    vicinae
    libnotify
    swappy
    networkmanagerapplet
    blueman
    hypridle
    hyprpicker
    # Fixes the window picker crashing when a special workspace has windows in it.
    # Drop once merged: https://github.com/Gustash/Hyprshot/pull/160
    (hyprshot.overrideAttrs (old: {
      patches =
        (old.patches or [])
        ++ [
          (fetchpatch {
            url = "https://github.com/Gustash/Hyprshot/commit/e9b9c07ee0063e3c182f040de59e33c1146417d1.patch";
            hash = "sha256-mJNT1JvRCxy01UmFAGh64JX7iPpzS4ZtEgP9htZIAOY=";
          })
        ];
    }))
    brightnessctl
    playerctl
    libsecret
    bibata-cursors
    colloid-icon-theme
    fluent-icon-theme
    kdePackages.breeze-icons
    qt6.qtwayland
    samba
  ];

  services.gvfs = {
    enable = true;
    package = pkgs.gvfs.override {samba = pkgs.samba;};
  };
  services.tumbler.enable = true;

  services.samba-wsdd.enable = true;

  environment.variables.NIXOS_OZONE_WL = "1";
}
