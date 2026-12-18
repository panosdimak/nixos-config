{pkgs, ...}: {
  imports = [
    ./common.nix
    ./default.nix
    ./modules/mangohud.nix
    ./modules/music-production.nix
  ];

  home.packages = with pkgs; [qpwgraph];

  # Persistent shells for SSH sessions from the laptop: `shpool attach <name>`.
  services.shpool = {
    enable = true;
    settings = {
      # starship shows the session name instead (env_var module)
      prompt_prefix = "";
      # Default is TERM/DISPLAY/LANG/SSH_AUTH_SOCK. The SSH_* vars let
      # starship's ssh_only hostname segment still show inside a session.
      forward_env = ["SSH_CONNECTION" "SSH_CLIENT" "SSH_TTY"];
    };
  };

  wayland.windowManager.hyprland.settings = {
    monitor = [
      {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      }
    ];

    env = [
      {_args = ["LIBVA_DRIVER_NAME" "nvidia"];}
      {_args = ["__GLX_VENDOR_LIBRARY_NAME" "nvidia"];}
      # Both ICDs: the 32-bit one keeps DXVK working for 32-bit games under Proton.
      {_args = ["VK_DRIVER_FILES" "/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json:/run/opengl-driver-32/share/vulkan/icd.d/nvidia_icd.json"];}
    ];

    device = [
      {
        name = "epic-mouse-v1";
        sensitivity = -0.5;
      }
    ];

    # Auto mode falls back to software cursors on NVIDIA, and those get baked
    # into grim/hyprshot captures (pointer shows up where the region drag ends).
    config.cursor.no_hardware_cursors = 0;
  };
}
