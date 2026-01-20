{
  inputs = {
    # nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-fork.url = "github:localcc/nixpkgs/unifi-datadir";
    nixpkgs-graalvm.url = "github:localcc/nixpkgs/graalvm";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    blackwall.url = "github:localcc/blackwall";

    bedrock-on-linux = {
      url = "github:Wyze3306/BedrockOnLinux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ghelper = {
      # url = "github:utajum/g-helper-linux?dir=nixos";
      url = "github:localcc/g-helper-linux/nix-ci?dir=nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sing = {
      # url = "git+file:///home/kate/dev/nix-sing";
      url = "github:localcc/nix-sing";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    secrets = {
      url = "git+ssh://forgejo@ssh-git.madoka.dev:2222/localcc/nixos-config-secrets.git";
      # url = "git+file:///home/kate/dev/nixos-config-secrets";
      # url = "git+file:///Users/kate/dev/nixos-config-secrets";
      flake = false;
    };
    private-services = {
      url = "git+ssh://forgejo@ssh-git.madoka.dev:2222/localcc/nixos-private-services.git";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        secrets.follows = "secrets";
        sing.follows = "sing";
      };
    };
    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ddns-client = {
      url = "github:uwu/ddns-client";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hrt-scraper = {
      url = "git+ssh://forgejo@ssh-git.madoka.dev:2222/localcc/hrt-scraper.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    proton-cachyos = {
      url = "github:powerofthe69/proton-cachyos-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gpu-switcher = {
      url = "github:localcc/gpu-switcher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gamescope-launcher = {
      url = "github:localcc/gamescope-launcher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nsight-graphics = {
      url = "github:localcc/nsight-graphics-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    superluminal = {
      url = "github:localcc/superluminal-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri-unstable.url = "github:YaLTeR/niri";
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.niri-unstable.follows = "niri-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ignis = {
      url = "github:/ignis-sh/ignis/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ignis-gvc = {
      url = "github:/ignis-sh/ignis-gvc/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    matugen = {
      url = "github:/InioX/matugen/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    awww = {
      url = "git+https://codeberg.org/LGFae/awww";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    NixVirt = {
      url = "https://flakehub.com/f/AshleyYakeley/NixVirt/*.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    colmena = {
      url = "github:zhaofengli/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    harmonia = {
      url = "github:nix-community/harmonia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    kimi-code = {
      url = "github:MoonshotAI/kimi-code/main";
    };
    opencode = {
      url = "github:anomalyco/opencode/dev";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    {
      self,
      nixpkgs,
      colmena,
      ...
    }@inputs:
    let
      inherit (inputs.nixpkgs) lib;

      systems = builtins.attrNames (builtins.readDir ./hosts);

      hostList = builtins.concatMap (
        system:
        map (host: { inherit system host; }) (
          builtins.filter (h: !lib.pathExists ./hosts/${system}/${h}/.not-a-host) (
            builtins.attrNames (builtins.readDir ./hosts/${system})
          )
        )
      ) systems;

      mkHost =
        system: hostname:
        let
          builder =
            if system == "darwin" then inputs.nix-darwin.lib.darwinSystem else inputs.nixpkgs.lib.nixosSystem;
          homeManager =
            if system == "darwin" then
              inputs.home-manager.darwinModules.home-manager
            else
              inputs.home-manager.nixosModules.home-manager;
          config = builder {
            specialArgs = { inherit inputs hostList; };
            modules = [
              ./hosts/${system}/${hostname}
              ./common
              ./common/${system}
              { config._module.args = { inherit hostname; }; }
              homeManager
              {
                home-manager.extraSpecialArgs = { inherit inputs hostname; };
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                home-manager.backupFileExtension = "bak";
              }
            ];
          };
          key = "${system}Configurations";
        in
        {
          ${key} = {
            ${hostname} = config;
          };
        };

      mkColmenaHost = hostname: {
        ${hostname} = {
          imports = [
            { config._module.args = { inherit hostname; }; }
            ./hosts/nixos/${hostname}
            ./hosts/nixos/${hostname}/colmena.nix
            ./common
            ./common/nixos
            inputs.home-manager.nixosModules.home-manager
            {
              home-manager.extraSpecialArgs = { inherit inputs hostname; };
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "bak";
            }
          ];
        };
      };

      hosts = builtins.concatMap (
        system:
        let
          hostnames = builtins.filter (h: !lib.pathExists ./hosts/${system}/${h}/.not-a-host) (
            builtins.attrNames (builtins.readDir ./hosts/${system})
          );
        in
        map (hostname: mkHost system hostname) hostnames
      ) systems;

      pkgsForSystem =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ ];
        };

      nixHosts = builtins.attrNames (builtins.readDir ./hosts/nixos);
      colmenaSystems = builtins.filter (
        hostname:
        let
          files = builtins.attrNames (builtins.readDir ./hosts/nixos/${hostname});
        in
        builtins.elem "colmena.nix" files
      ) nixHosts;
      colmenaHosts = map (hostname: mkColmenaHost hostname) colmenaSystems;
    in
    {
      colmenaHive = colmena.lib.makeHive self.outputs.colmena;

      colmena = {
        meta = {
          nixpkgs = pkgsForSystem "x86_64-linux";
          specialArgs = {
            inherit inputs hostList;
          };
        };
      }
      // builtins.foldl' lib.recursiveUpdate { } colmenaHosts;
    }
    // builtins.foldl' lib.recursiveUpdate { } hosts;
}
