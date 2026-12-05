{
  config,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    ./hardware.nix

    # Common system profile used by all hosts
    ../../profiles/common.nix

    # Host-specific hardware/stack choices
    ../../modules/amd.nix
    ../../modules/nvidia.nix
    ../../modules/graphics-32bit.nix
    ../../modules/audio.nix
    ../../modules/radicale.nix
    ../../modules/home-assistant.nix
    ../../modules/openssh.nix
    ../../modules/remote-builder.nix

    inputs.openlogi.nixosModules.default
  ];

  # nixpkgs ships its own programs.openlogi (tagged release, no agent service),
  # which collides with the flake's module.
  disabledModules = ["programs/openlogi.nix"];

  system.stateVersion = "25.05";
  networking.hostName = "ryzen-desktop";

  profiles.audio.lowLatency = true;

  programs.steam = {
    enable = true;

    # Inherited by every game, so MangoHud's Vulkan layer activates without
    # per-game launch options. Opt out with DISABLE_MANGOHUD=1 %command%.
    package = pkgs.steam.override {
      extraEnv.MANGOHUD = "1";
    };
  };

  programs.coolercontrol.enable = true;

  programs.openlogi = {
    enable = true;
    launchAtLogin = true;
  };

  # Stock 200 W buys ~3.5% more clock for 8.5 °C and 31 W. nvidia-persistenced
  # keeps the driver initialized, otherwise the limit resets once no client
  # holds the GPU open.
  systemd.services.nvidia-power-limit = {
    description = "GPU power limit";
    after = ["nvidia-persistenced.service"];
    wants = ["nvidia-persistenced.service"];
    wantedBy = ["multi-user.target"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${config.hardware.nvidia.package.bin}/bin/nvidia-smi --power-limit=170";
    };
  };

  # Monthly bit-rot scrub of the btrfs data disk
  services.btrfs.autoScrub = {
    enable = true;
    fileSystems = ["/data"];
  };

  users.users.panos.extraGroups = ["i2c"];
}
