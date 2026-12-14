{

  description = "RlWoS";

  inputs = {

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dcal = {
      url = "github:duxlabs-dev/dux-calendar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dfiles = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    clan-core = {
      url = "https://git.clan.lol/clan/clan-core/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    affinity-nix.url = "github:mrshmllow/affinity-nix";

  };

  outputs =
    {
      self,
      nixpkgs,
      clan-core,
      ...
    }@inputs:
    let
      common = [
        inputs.home-manager.nixosModules.home-manager
        ./modules
      ];

      clan = clan-core.lib.clan {
        inherit self;
        specialArgs = { inherit inputs; };
        meta.name = "rlwos";

        inventory.instances = {

          sshd = {
            roles.server.tags.all = { };
            roles.server.settings = {
              certificate.enable = false;
              authorizedKeys.stybr = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN0LkhPdYXtN16+2ZZGLEjomNCHc5UbmokZISc5Qo2r9 stybr@rlw-work";
            };
          };

          user-root = {
            module = {
              name = "users";
              input = "clan-core";
            };
            roles.default.machines.rlw-work = { };
            roles.default.machines.rlw-nuc = { };
            roles.default.machines.rlw-center = { };
            roles.default.machines.rlw-ziggy = { };
            roles.default.settings = {
              user = "root";
              prompt = true;
              share = true;
              groups = [ ];
            };
          };

          user-stybr = {
            module = {
              name = "users";
              input = "clan-core";
            };
            roles.default.machines.rlw-work = { };
            roles.default.machines.rlw-nuc = { };
            roles.default.machines.rlw-center = { };
            roles.default.machines.rlw-ziggy = { };
            roles.default.settings = {
              user = "stybr";
              prompt = true;
              share = true;
            };
          };

          user-ziggy = {
            module = {
              name = "users";
              input = "clan-core";
            };
            roles.default.machines.rlw-ziggy = { };
            roles.default.settings = {
              user = "ziggy";
              prompt = true;
              groups = [ "networkmanager" ];
            };
          };

          syncthing = {

            module = {
              name = "syncthing";
              input = "clan-core";
            };

            roles.peer.machines.rlw-work.settings.folders.wallpapers.type = "sendonly";
            roles.peer.machines.rlw-center.settings.folders.wallpapers.type = "receiveonly";

            roles.peer.settings = {
              extraDevices.graphene.id = "QE7OQJH-HHGSHH4-7HBN4AC-UQQOVOZ-KDNA2BN-JRT7WMY-6CFRGYU-SAYCRQA";
              folders = {
                wallpapers = {
                  path = "/home/stybr/Pictures/wallpapers/current";
                  devices = [
                    "rlw-work"
                    "rlw-center"
                  ];
                };
                roam = {
                  path = "/home/stybr/Documents/roam";
                  devices = [
                    "rlw-work"
                    "graphene"
                  ];
                  type = "sendonly";
                };
                slob = {
                  path = "/home/stybr/Documents/slob";
                  devices = [
                    "rlw-work"
                    "graphene"
                  ];
                  type = "sendonly";
                };
                epub = {
                  path = "/home/stybr/Documents/epub";
                  devices = [
                    "rlw-work"
                    "graphene"
                  ];
                  type = "sendonly";
                };
              };
            };

            roles.peer.extraModules = [
              { services.syncthing.user = "stybr"; }
            ];

          };

        };

        machines = {

          rlw-work = {
            nixpkgs.hostPlatform = "x86_64-linux";
            imports = common ++ [
              ./modules/intel.nix
              ./modules/android.nix
              ./modules/desktop.nix
              ./modules/virtualisation.nix
              ./modules/printing.nix
              ./modules/kodi.nix
              ./modules/retroarch.nix
              ./modules/php-legacy.nix
              ./modules/affinity.nix
            ];
          };

          rlw-center = {
            nixpkgs.hostPlatform = "x86_64-linux";
            imports = common ++ [
              ./modules/amd.nix
              ./modules/desktop.nix
              ./modules/kodi.nix
              ./modules/gaming.nix
              ./modules/retroarch.nix
              ./modules/flatpak.nix
            ];
          };

          rlw-nuc = {
            nixpkgs.hostPlatform = "x86_64-linux";
            imports = common ++ [
              ./modules/intel.nix
              ./modules/media.nix
              ./modules/minecraft.nix
              ./modules/monitoring.nix
              ./modules/torrent.nix
              ./modules/calendar.nix
              ./modules/searxng.nix
              ./modules/vaultwarden.nix
              ./modules/audiobookshelf.nix
            ];
          };

          rlw-ziggy = {
            nixpkgs.hostPlatform = "x86_64-linux";
            imports = common ++ [
              ./modules/intel.nix
              ./modules/plasma.nix
              ./modules/affinity.nix
            ];
          };

        };
      };

    in
    {
      inherit (clan.config) nixosConfigurations nixosModules clanInternals;
      clan = clan.config;

      devShells.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.mkShell {
        packages = [ clan-core.packages.x86_64-linux.clan-cli ];
      };
    };
}
