{
  pkgs,
  inputs,
  osConfig,
  ...
}: let
  # OnlyOffice bundles its own Qt5 with only the xcb platform plugin (no
  # Wayland), so it always runs under XWayland. Paired with Hyprland's
  # xwayland.force_zero_scaling (see hyprland.nix), the compositor no longer
  # magnifies its buffer — so we hand Qt the monitor scale directly for a crisp
  # render. Per-app (not a session var) so native-Wayland Qt apps like DMS don't
  # double-scale. Laptop eDP-1 is 1.2; desktop is 1 (a no-op).
  onlyofficeQtScale =
    if osConfig.networking.hostName == "inspiron-15"
    then "1.2"
    else "1";
  onlyoffice = pkgs.symlinkJoin {
    name = "onlyoffice-desktopeditors-scaled";
    paths = [pkgs.onlyoffice-desktopeditors];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/onlyoffice-desktopeditors \
        --set QT_SCALE_FACTOR ${onlyofficeQtScale}
    '';
  };
in {
  home.username = "panos";
  home.homeDirectory = "/home/panos";
  home.stateVersion = "25.05";

  home.packages = with pkgs; [
    # Core utilities
    coreutils
    gnused
    gawk
    findutils
    bashInteractive
    curl
    wget
    zip
    unzip
    tree
    fastfetch
    jq

    # Editors / Writing
    obsidian
    onlyoffice # wrapper above: XWayland + QT_SCALE_FACTOR for crisp scaling
    evince
    featherpad
    kdePackages.ghostwriter

    # Terminal / Shell
    ghostty
    kitty-themes
    starship
    lsd
    procs
    yazi
    ncdu
    duf
    dust

    # Clipboard / Screenshot / OCR
    wl-clipboard
    grim
    slurp
    charm-freeze
    tesseract

    # Media
    celluloid
    gapless
    nomacs
    qimgv
    kdePackages.gwenview
    spotifast
    spotify

    # Internet
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta
    mullvad-browser
    inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.helium-widevine
    telegram-desktop
    signal-desktop
    qbittorrent
    proton-vpn
    slack
    thunderbird

    # AI
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Theming
    matugen

    # System utilities
    nautilus
    ffmpegthumbnailer # video thumbnails in nautilus
    btop
    cpuid
    cpu-x
    hardinfo2
    mission-center
    resources
    gnome-calculator
    warp
    hyperfine
    wdisplays

    # Archive utils
    p7zip
    unrar
    file-roller

    # Tools
    localsend
    waypipe # run single GUI apps over SSH: waypipe ssh desktop <app>
    monero-gui

    # Misc
    sl
    cowsay
    fortune
    lolcat
  ];

  programs.obs-studio = {
    enable = true;
    plugins = [pkgs.obs-studio-plugins.obs-pipewire-audio-capture];
  };

  programs.vesktop.enable = true;
  # Vesktop's built-in arRPC doesn't detect running games here, so run a
  # standalone arRPC as the game/activity source. Pair it with Vencord's
  # "WebRichPresence (arRPC)" plugin, which connects to it on port 1337.
  services.arrpc.enable = true;

  services.syncthing.enable = true;

  services.kdeconnect = {
    enable = true;
    indicator = true; # Adds the system tray indicator
  };

  programs.home-manager.enable = true;

  xdg.desktopEntries."zen-beta" = {
    name = "Zen Browser Beta";
    exec = "zen-beta %U";
    icon = "zen-browser";
    categories = ["Network" "WebBrowser"];
    mimeType = [
      "text/html"
      "text/xml"
      "application/xhtml+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
    ];
    terminal = false;
  };

  # The zen-beta.desktop file declares Icon=zen-browser, but no such file
  # exists in the active icon themes. Quickshell-overview's icon lookup goes
  # strictly by that name (no class-name fallback like DMS), so it renders the
  # missing-icon rectangle. Symlink Fluent's zen-browser.svg into hicolor so
  # the name resolves for every consumer.
  home.file.".local/share/icons/hicolor/scalable/apps/zen-browser.svg".source = "${pkgs.fluent-icon-theme}/share/icons/Fluent-dark/scalable/apps/zen-browser.svg";
}
