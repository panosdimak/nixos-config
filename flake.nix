{
  description = "My NixOS configuration";

  inputs = {
    # Base Nixpkgs
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Home Manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Musnix
    musnix = {
      url = "github:musnix/musnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Zen browser
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # Helium, a Chromium browser (not in nixpkgs)
    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # San Francisco Fonts | Apple Fonts
    # apple-fonts = {
    #   url = "github:Lyndeno/apple-fonts.nix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # Quickshell (built from source for full DankMaterialShell features).
    # Pulled from the GitHub mirror rather than upstream git.outfoxxed.me, which
    # goes unreachable often enough to wedge an eval on any machine that has not
    # already cached the source. Same commits, so the lock hash is unaffected.
    quickshell = {
      url = "git+https://github.com/quickshell-mirror/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-desktop = {
      url = "github:patrickjaja/claude-desktop-extra";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openlogi = {
      url = "github:AprilNEA/OpenLogi?dir=packaging";
    };

    # Workspace overview plugin, pinned to the commit for the current Hyprland
    hyprexpo = {
      url = "github:sandwichfarm/hyprexpo/d54a70dcb75bd6812dc4609815e57943eafa8f51";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    musnix,
    zen-browser,
    ...
  } @ inputs: let
    # Shared modules included in every host configuration
    commonModules = [
      home-manager.nixosModules.home-manager
      musnix.nixosModules.musnix
    ];

    # Home Manager settings shared across all hosts
    mkHome = hostModule: {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.backupFileExtension = "hm-bak";
      home-manager.users.panos = import hostModule;
      home-manager.extraSpecialArgs = {inherit inputs;};
    };
  in {
    nixosConfigurations = {
      ryzen-desktop = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        system = "x86_64-linux";
        modules =
          [
            ./nixos/hosts/ryzen-desktop
            (mkHome ./home/ryzen-desktop.nix)
          ]
          ++ commonModules;
      };

      inspiron-15 = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        system = "x86_64-linux";
        modules =
          [
            ./nixos/hosts/inspiron-15
            (mkHome ./home/inspiron-15.nix)
          ]
          ++ commonModules;
      };
    };
  };
}
