{
  description = "NixOS";
  inputs = {
    #############
    ## Nixpkgs ##
    #############
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs";
    nixpkgs-rolling.url = "github:nixos/nixpkgs";
    nixpkgs-personal.url = "git+https://git.lillypond.name/dmoeller/nixpkgs-personal";

    ## Home-Server
    lillypond.url = "git+https://git.lillypond.name/dmoeller/Home-Server";

    ##########
    ## Pins ##
    ##########
    nixpkgs-spotifyPin.url = "github:nixos/nixpkgs/da5ad661ba4e5ef59ba743f0d112cbc30e474f32";

    #############
    ## Desktop ##
    #############
    hyprland = {
      url = "github:hyprwm/Hyprland/v0.54.1-b";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprdynamicmonitors.url = "github:fiffeek/hyprdynamicmonitors";
    hyprsplit = {
      url = "github:shezdy/hyprsplit/legacy";
      inputs.hyprland.follows = "hyprland";
    };
    stylix = {
      url = "github:danth/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quickshell = {
      url = "git+https://git.outfoxxed.me/quickshell/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms.url = "github:AvengeMedia/DankMaterialShell";
    dms-plugin-registry = {
      url = "github:AvengeMedia/dms-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.noctalia-qs.follows = "noctalia-qs";
    };
    noctalia-qs = {
      url = "github:noctalia-dev/noctalia-qs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    frame-shell.url = "github:konsti219/frame-shell";

    ###########
    ## Tools ##
    ###########
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    blender-cuda.url = "github:edolstra/nix-warez?dir=blender";
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    lemonake = {
      url = "github:passivelemon/lemonake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-xl.url = "github:passivelemon/nix-xl";
    nixgl.url = "github:nix-community/nixGL";
    gram-extensions.url = "git+https://codeberg.org/niklaskorz/nix-gram-extensions.git";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.darwin.follows = "";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      nixpkgs-rolling,
      nixpkgs-personal,
      nixpkgs-spotifyPin,
      home-manager,
      nix-flatpak,
      blender-cuda,
      hyprsplit,
      hyprdynamicmonitors,
      quickshell,
      dms,
      dms-plugin-registry,
      noctalia,
      frame-shell,
      nix-index-database,
      agenix,
      nixos-hardware,
      lemonake,
      nix-xl,
      nixgl,
      gram-extensions,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      lib = nixpkgs.lib;
      modulesFolder = ./modules;
      hostsFolder = ./hosts;

      var = import ./baseplate/vars.nix;
      fun = import ./baseplate/functions.nix {
        inherit lib;
        inherit modulesFolder;
        inherit hostsFolder;
      };

      ########## -- ##########

      commonNixModules = [
        ./baseplate/module-options.nix
        ./baseplate/nix-main.nix
        ./baseplate/overlays.nix
        ./secrets/secrets-nix.nix
        ./baseplate/temp-update-fixes.nix
        inputs.stylix.nixosModules.stylix
        nix-flatpak.nixosModules.nix-flatpak
        home-manager.nixosModules.home-manager
        agenix.nixosModules.default
        hyprdynamicmonitors.nixosModules.default
        nix-index-database.nixosModules.default
        dms-plugin-registry.nixosModules.default
        frame-shell.nixosModules.host

      ];

      commonHmModules = [
        ./baseplate/hm-main.nix
        ./baseplate/module-options.nix
        # inputs.stylix.homeModules.stylix
        nix-xl.homeModules.nix-xl
      ];

      permittedInsecurePackages = [
        "openssl-1.1.1w"
        "electron-39.8.10"
      ];

      importOverlays = dir: map import (lib.filesystem.listFilesRecursive dir);
      nixpkgsOverlays = importOverlays ./modules/overlays;

      ########## -- ##########

      commonArgs = {
        inherit inputs var fun;
        pkgs-spotifyPin = import nixpkgs-spotifyPin {
          inherit system;
          overlays = nixpkgsOverlays;
          config = {
            allowUnfree = true;
            permittedInsecurePackages = permittedInsecurePackages;
          };
        };
        unstable = import nixpkgs-unstable {
          inherit system;
          overlays = nixpkgsOverlays;
          config = {
            allowUnfree = true;
            permittedInsecurePackages = permittedInsecurePackages;
          };
        };
        rolling = import nixpkgs-rolling {
          inherit system;
          overlays = nixpkgsOverlays;
          config = {
            allowUnfree = true;
            permittedInsecurePackages = permittedInsecurePackages;
          };
        };
        pkgs-personal = nixpkgs-personal.packages.${system};
      };

      mkHost =
        host: extraNixModules: extraHmImports:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = commonArgs // {
            inherit host;
          };
          modules = [
            {
              nixpkgs.config = {
                allowUnfree = true;
                permittedInsecurePackages = permittedInsecurePackages;
              };
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = commonArgs // {
                  inherit host;
                };
                users.${var.username}.imports = commonHmModules ++ extraHmImports ++ [ ];
              };
            }
          ]
          ++ commonNixModules
          ++ extraNixModules
          ++ [ ];
        };

    in
    {
      publicSSHKeys = fun.hostSSHKeys;
      nixosConfigurations = {
        pc =
          mkHost "pc"
            [
              ## Nix Modules
            ]
            [
              ## Hm Modules
            ];

        laptop =
          mkHost "laptop"
            [
              ## Nix Modules
              nixos-hardware.nixosModules.framework-13-7040-amd
            ]
            [
              ## Hm Modules
            ];
      };
    };
}
