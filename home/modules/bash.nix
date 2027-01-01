{
  lib,
  pkgs,
  ...
}: {
  programs.bash = {
    enable = true;

    historyControl = ["ignoredups" "ignorespace"];
    historySize = 10000;
    historyFileSize = 20000;

    initExtra = lib.mkMerge [
      ''
        devshell() {
          cp "$HOME/nixos-config/shells/$1/flake.nix" .
          echo "use flake" > .envrc
          direnv allow
        }
      ''

      ''
        if [[ -f ~/.dots/bash/aliases.bash ]]; then
          source ~/.dots/bash/aliases.bash
        fi
      ''
      # shpool starts shells from its daemon, so kitty never gets to inject its
      # shell integration there. Load it by hand so cwd tracking and remote
      # file links keep working inside shpool sessions. It has to come last,
      # like kitty's own injection: starship and direnv rewrite PROMPT_COMMAND
      # and would drop kitty's hook otherwise.
      (lib.mkOrder 2000 ''
        if [[ -n $SHPOOL_SESSION_NAME && -z $KITTY_SHELL_INTEGRATION ]]; then
          KITTY_SHELL_INTEGRATION=enabled
          source ${pkgs.kitty}/lib/kitty/shell-integration/bash/kitty.bash
        fi
      '')
    ];

    shellAliases = {
      # NixOS
      nixbuildflake = "sudo nixos-rebuild switch -L --flake ~/nixos-config#$(hostname)";
      nixclean = "sudo nix-collect-garbage -d";
      nixoptimize = "nix-store --optimise";

      vim = "nvim";

      # ls aliases
      ls = "lsd";
      ll = "lsd -l";
      la = "lsd -a";
      lla = "lsd -la";
      tree = "lsd --tree";

      # Quick navigation
      home = "cd ~";
      config = "cd ~/nixos-config";

      # Remote work on the desktop
      desk = "kitten ssh desktop";
    };
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
  };
}
