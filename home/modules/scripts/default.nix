{
  config,
  lib,
  pkgs,
  osConfig,
  ...
}: let
  # Each script's body lives next to this file as <name>.sh.
  script = name: runtimeInputs:
    pkgs.writeShellApplication {
      inherit name runtimeInputs;
      text = builtins.readFile ./${name}.sh;
    };

  isLaptop = osConfig.networking.hostName == "inspiron-15";
in {
  home.packages =
    [
      (script "yt-ts" (with pkgs; [yt-dlp jq wl-clipboard coreutils gnused]))
      (script "clip-to-phone" (with pkgs; [config.services.kdeconnect.package coreutils findutils gnugrep libnotify wl-clipboard]))
    ]
    ++ lib.optionals isLaptop [
      (script "clip-to-desktop" (with pkgs; [coreutils gnugrep libnotify openssh wl-clipboard]))
    ];
}
