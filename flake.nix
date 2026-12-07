{
  description = "My Home-Manager and NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Determinate Systems Nix
    determinate.url = "github:DeterminateSystems/determinate/main"; 

     # Nix User Repository
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Hardware modules
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Impermanence
    impermanence.url = "github:nix-community/impermanence";

    # Secret management
    sops-nix.url = "github:Mic92/sops-nix";

    # Podman Quadlet
    quadlet-nix.url = "github:SEIAROTg/quadlet-nix";
    
    # Hyprland-git
    hyprland.url = "github:hyprwm/Hyprland";
    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins";
      inputs.hyprland.follows = "hyprland";
    };

    # Niri
    niri = {
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nirinit = {
      url = "github:amaanq/nirinit";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # DankMaterialShell
    dms = {
      url = "github:duxlabs-dev/dux-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quickshell = {
      url = "git+https://git.outfoxxed.me/quickshell/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dfiles = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-plugin-registry = {
      url = "github:AvengeMedia/dms-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # CachyOS kernel
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    # Declarative Flatpak
    flatpaks.url = "github:in-a-dil-emma/declarative-flatpak/dev";

    # SteamDeck plugins
    jovian.url = "github:Jovian-Experiments/Jovian-NixOS/development";

    # Degoog search engine
    degoog = {
      url = "github:degoog-org/degoog";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative libvirt (VulnHub lab on melchior)
    NixVirt = {
      url = "https://flakehub.com/f/AshleyYakeley/NixVirt/*.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Blog source (zerodya.net)
    blog = {
      url = "github:Zerodya/zerodya.net";
      flake = false;
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    determinate,
    nur,
    nixos-hardware,
    impermanence,
    sops-nix,
    quadlet-nix,
    nix-cachyos-kernel,
    flatpaks,
    jovian,
    ...
  } @ inputs:

  let
    username = "alpha";

    desktop = "eva01";
    laptop = "eva02";

    pi4 = "casper";
    thinkcentre = "melchior";
    optiplex = "balthasar";

    recovery-iso = "ritsuko";
  in 
  
  {
    nixosConfigurations = {
      # ~~ Desktop | Ryzen 5 5600X, Radeon 6700XT, 16GB RAM ~~
      ${desktop} = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit username;
          inherit desktop; # pass hostname
        };
        system = "x86_64-linux";

        modules = [
          ./system/core/default.nix # Core config
          ./system/desktop/common/default.nix # Desktop common config

          ./hosts/desktop/${desktop}/default.nix # Host specific system config

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./hosts/desktop/${desktop}/home.nix; # Host specific home config
            home-manager.extraSpecialArgs = {
              inherit inputs;
              inherit username;
            };
          }
          
          determinate.nixosModules.default # Determinate Systems Nix
          nur.modules.nixos.default # Nix User Repository
          flatpaks.nixosModules.default # Declarative Flatpak
          jovian.nixosModules.default # SteamDeck plugins
          sops-nix.nixosModules.sops # Secret management

          # Personal packages
          { nixpkgs.overlays = [( final: prev: {
            tonelib-gfx-478 = final.callPackage ./pkgs/tonelib-gfx-4.7.8 {}; 
            keypeek = final.callPackage ./pkgs/keypeek {};
            } )]; 
          }
        ];
      };


      # ~~ Laptop | Thinkpad E15 Gen 1, i5-10210U, 16GB RAM ~~
      ${laptop} = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit username;
          inherit laptop; # pass hostname
        };
        system = "x86_64-linux";

        modules = [
          ./system/core/default.nix # Core config
          ./system/desktop/common/default.nix # Desktop common config

          ./hosts/desktop/${laptop}/default.nix # Host specific system config

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./hosts/desktop/${laptop}/home.nix; # Host specific home config
            home-manager.extraSpecialArgs = {
              inherit inputs;
              inherit username;
            };
          }
          
          determinate.nixosModules.default # Determinate Systems Nix
          nur.modules.nixos.default # Nix User Repository
          nixos-hardware.nixosModules.lenovo-thinkpad-e14-intel # Hardware module
          flatpaks.nixosModules.default # Declarative Flatpak

          # Personal packages
          { nixpkgs.overlays = [( final: prev: {
            tonelib-gfx-478 = final.callPackage ./pkgs/tonelib-gfx-4.7.8 {}; 
            keypeek = final.callPackage ./pkgs/keypeek {};
            } )]; 
          }
        ];
      };


      # ~~ Server | Raspberry Pi 4B ~~
      ${pi4} = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit username;
          inherit pi4; # pass hostname
        };
        system = "x86_64-linux";

        modules = [
          ./system/core/default.nix # Core config
          ./system/server/common/default.nix # Server common config

          ./hosts/server/${pi4}/default.nix # Host specific system config

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./hosts/server/${pi4}/home.nix;  # Host specific home config
            home-manager.extraSpecialArgs = {
              inherit inputs;
              inherit username;
            };
          }

          determinate.nixosModules.default # Determinate Systems Nix
          sops-nix.nixosModules.sops # Secret management
          quadlet-nix.nixosModules.quadlet # Podman Quadlet
        ];
      };

      # ~~ Server | ThinkCentre M720q ~~
      ${thinkcentre} = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit username;
          inherit thinkcentre; # pass hostname
        };
        system = "x86_64-linux";

        modules = [
          ./system/core/default.nix # Core config
          ./system/server/common/default.nix # Server common config

          ./hosts/server/${thinkcentre}/default.nix # Host specific system config

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./hosts/server/${thinkcentre}/home.nix; # Host specific home config
            home-manager.extraSpecialArgs = {
              inherit inputs;
              inherit username;
            };
          }

          determinate.nixosModules.default # Determinate Systems Nix
          impermanence.nixosModules.impermanence # Impermanence
          sops-nix.nixosModules.sops # Secret management
          quadlet-nix.nixosModules.quadlet # Podman Quadlet
        ];
      };

      # ~~ Server | OptiPlex 7010, GOAD-Light lab ~~
      ${optiplex} = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit username;
          inherit optiplex; # pass hostname
        };
        system = "x86_64-linux";

        modules = [
          ./system/core/default.nix # Core config
          ./system/server/common/default.nix # Server common config

          ./hosts/server/${optiplex}/default.nix # Host specific system config

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./hosts/server/${optiplex}/home.nix; # Host specific home config
            home-manager.extraSpecialArgs = {
              inherit inputs;
              inherit username;
            };
          }

          determinate.nixosModules.default # Determinate Systems Nix
          sops-nix.nixosModules.sops # Secret management
          quadlet-nix.nixosModules.quadlet # Podman Quadlet
        ];
      };

      # ~~ Recovery ISO ~~
      ${recovery-iso} = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit recovery-iso;
        };
        system = "x86_64-linux";
        modules = [
          "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
          ./hosts/other/ritsuko/default.nix
        ];
      };

    };
  };
}
