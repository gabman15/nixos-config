{
  description = "My Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      # inputs.nixpkgs.follows = "nixpkgs-unstable";
      # inputs.nixpkgs-stable.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gabe-backgrounder = {
      url = "github:gabman15/gabe-backgrounder";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mpd-albumart = {
      url = "github:gabman15/mpd-albumart";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mpv-remote-node = {
      url = "github:gabman15/mpv-remote-node";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gensoquote = {
      url = "github:gabman15/gensoquote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    jbwar22-mpv-scripts = {
      url = "github:jbwar22/mpv-scripts";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mavica-scripts = {
      url = "github:jbwar22/mavica-scripts";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:danth/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-gaming = {
      url = "github:fufexan/nix-gaming/master";
      # inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, home-manager, stylix, self, ... }@inputs : let
    custom-lib = import ./common/lib.nix nixpkgs.lib;
    lib = nixpkgs.lib.extend (_: _: custom-lib);
    nixoshosts = [ "yukari" "patchouli" "suwako" "koishi" "rikako" ];
    homemgrhosts = [ "gensokyo" "nitori" "aya" ];
    hosts = import ./common/hosts.nix lib;
    forAllNixOsHosts = nixpkgs.lib.genAttrs hosts.nixoshosts;
    forAllHomeMgrHosts = nixpkgs.lib.genAttrs hosts.homemgrhosts;
    nixosUnfreePkgs = [
      "nvidia-x11"
      "nvidia-settings"
      "nvidia-persistenced"
    ];
    homeUnfreePkgs = [
      "np2kai"
      "posy-cursors"
      "discord"
      "discord-unwrapped"
      "steam"
      "steam-unwrapped"
      "corefonts"
      "vista-fonts"
      "intellij-idea"
      "makemkv"
    ];
    channels = {
      stable = inputs.nixpkgs;
      unstable = inputs.nixpkgs-unstable;
    };
    custom-overlay = import ./common/overlays/custom.nix lib;
    unstable-overlay = final: _prev: {
      unstable = import inputs.nixpkgs-unstable {
        system = "x86_64-linux";
      };  
    };
    my-system = "x86_64-linux";
  in rec {
    nixosConfigurations = forAllNixOsHosts (host: nixpkgs.lib.nixosSystem {
      system = my-system;
      modules = [
        ./modules/nixos/hosts/common
        ./modules/nixos/hosts/${host}
        ./modules/themes
        ./modules/opts
        inputs.stylix.nixosModules.stylix
        inputs.home-manager.nixosModules.home-manager
        inputs.disko.nixosModules.disko
        inputs.agenix.nixosModules.default
        inputs.nixos-wsl.nixosModules.default
        {
          nixpkgs.overlays = [custom-overlay unstable-overlay];
          stylix.homeManagerIntegration.autoImport = false;
          networking.hostName = host;
          custom.opts.hostname = host;
          custom.opts.username = hosts.username host;
          home-manager.useGlobalPkgs = true;
          home-manager.users.${hosts.username host} = {
            imports = [
              ./modules/home/hosts/common
              ./modules/home/hosts/${host}
              ./modules/themes
              ./modules/opts
              inputs.nix-index-database.homeModules.nix-index
              inputs.stylix.homeModules.stylix
              inputs.agenix.homeManagerModules.default
            ];
            custom.opts.hostname = host;
            custom.opts.username = hosts.username host;
            stylix.overlays.enable = false;
          };
          home-manager.extraSpecialArgs = {
            inherit inputs;
            lib = lib.extend (_: _: inputs.home-manager.lib);
            outputs = self;
          };
          nixpkgs.config.allowUnfreePredicate = pkg:
            builtins.elem (nixpkgs.lib.getName pkg) (nixosUnfreePkgs ++ homeUnfreePkgs);
        }
      ];
      specialArgs = {
        inherit inputs lib;
        outputs = self;
      };
    });

    homeConfigurations = let
      system = my-system;
      pkgs = nixpkgs.legacyPackages.${my-system};
    in
      forAllHomeMgrHosts (host: inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          stylix.homeModules.stylix
          inputs.nix-index-database.homeModules.nix-index
          inputs.agenix.homeManagerModules.default
          ./modules/home/hosts/common
          ./modules/home/hosts/${host}
          ./modules/themes
          ./modules/opts
          {
            nixpkgs.overlays = import ./common/overlays inputs lib;
            home.username = hosts.username host;
            custom.opts.hostname = host;
            custom.opts.username = hosts.username host;
            home.homeDirectory = "/home/${hosts.username host}";
            nixpkgs.config.allowUnfreePredicate = pkg:
              builtins.elem (nixpkgs.lib.getName pkg) homeUnfreePkgs;
          }
        ];
        extraSpecialArgs = {
          inherit inputs;
          lib = lib.extend (_: _: inputs.home-manager.lib);
          outputs = self;
        };
      });

    packages."x86_64-linux" = let
      pkgs = import inputs.nixpkgs-unstable {
        system = "x86_64-linux";
        overlays = [ inputs.emacs-overlay.overlays.default ];
        config.allowUnfreePredicate = pkg:
          builtins.elem (nixpkgs.lib.getName pkg) [
            "intelephense"
          ];
      };
    in
      {
        emacs-dev = import ./packages/emacs.nix pkgs "dev";
        emacs = import ./packages/emacs.nix pkgs "minimal";
      };
  };
}
