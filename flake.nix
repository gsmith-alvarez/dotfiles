{
  description = "NixOS configuration";

  # Literal set required here: the flake schema rejects computed nixConfig values.
  # Keep in sync with lib/caches.nix (consumed by modules/core).
  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
      "https://noctalia.cachix.org"
      "https://retorquere.cachix.org"
    ];

    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "retorquere.cachix.org-1:DXyflyaoVSgamtgmzgZk1L1m868q6c/zN89ewzEwmqQ="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Kept on its own nixpkgs lock for fast-moving LLM packages and cache.numtide.com hits
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };

    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lumine-capture = {
      url = "github:Netflate/LumineCapture";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    yazi-flavors = {
      url = "github:aguirre-matteo/nix-yazi-flavors";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wayscriber = {
      url = "github:devmobasa/wayscriber";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hex = {
      url = "github:anomalyco/hex";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    betterspice = {
      url = "https://github.com/arwidcool/BetterSPICE/releases/download/betterspice-v1.1.0/betterspice-flake-1.1.0.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      homeManagerModules = [
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            # Share each host's system nixpkgs evaluation rather than instantiating a duplicate package set.
            useGlobalPkgs = true;
            # Install user packages directly to /etc/profiles/per-user to integrate with system search paths.
            useUserPackages = true;

            extraSpecialArgs = { inherit inputs; };

            users.giovanni = import ./home;

            # Back up unmanaged conflicting files to .backup instead of aborting activation.
            backupFileExtension = "backup";
          };
        }
      ];

      mkHost =
        host:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            host
          ]
          ++ homeManagerModules;
        };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
      checks.x86_64-linux = import ./checks {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        inherit (nixpkgs) lib;
        homes = {
          wolfgang = self.nixosConfigurations.wolfgang.config.home-manager.users.giovanni;
          easley = self.nixosConfigurations.easley.config.home-manager.users.giovanni;
        };
      };
      devShells.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.mkShell {
        packages = with nixpkgs.legacyPackages.x86_64-linux; [
          nixfmt
          statix
          deadnix
          python3
          brush
          luajit
          niri
          sops
          age
          ssh-to-age
        ];
      };

      # Standalone home-manager config so read-only commands
      # (e.g. `home-manager news --flake .`) work.
      # NOTE: use `nh os switch` for actual activation — the NixOS module owns this.
      homeConfigurations.giovanni = home-manager.lib.homeManagerConfiguration {
        pkgs = self.nixosConfigurations.wolfgang.pkgs;
        modules = [
          ./home
        ];

        extraSpecialArgs = { inherit inputs; };
      };

      nixosConfigurations = {
        # Laptop host.
        wolfgang = mkHost ./hosts/wolfgang;
        # Desktop host.
        easley = mkHost ./hosts/easley;
      };

    };
}
