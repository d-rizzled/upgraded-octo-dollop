{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    quadra.url = "github:QuadraHQ/quadra";

    yami = {
      url = "github:Trendorin/yami";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    easyanticheat-eos = {
      url = "github:nonetrix/eac-services-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium-browser = {
      url = "github:ominit/helium-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    artcraft = {
      url = "github:Hy4ri/artcraft-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      specialArgs = { inherit inputs; };

      modules = [
        ./configuration.nix

        inputs.yami.nixosModules.default
        inputs.home-manager.nixosModules.default
        inputs.easyanticheat-eos.nixosModules.default

        {
          programs.yami.enable = true;

          services.easyanticheat-eos.enable = true;

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;

            users.fyn = {
              imports = [ inputs.yami.homeManagerModules.default ];

              programs.yami.enable = true;

              home.stateVersion = "25.11";
            };
          };
        }

        ({ pkgs, lib, ... }: {
          environment.systemPackages = [
            inputs.quadra.packages.${pkgs.stdenv.hostPlatform.system}.quadra
            inputs.helium-browser.packages.${pkgs.stdenv.hostPlatform.system}.helium
          ] ++ (with pkgs; [
            # from artcraft-flake overlay, pick the apps you want
            photocraft
            filmcraft
            # vectorcraft lightcraft effectcraft designcraft pdfcraft ...
          ]);

          nixpkgs.overlays = [
            inputs.nix-cachyos-kernel.overlays.pinned
            inputs.artcraft.overlays.default
          ];

          nixpkgs.config.allowUnfreePredicate = pkg:
            builtins.elem (lib.getName pkg) [ "easyanticheat-eos" ];

          nix.settings = {
            substituters = [ "https://cache.lantian.pub/lantian" ];
            trusted-public-keys = [
              "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
            ];

          };
        })
      ];
    };
  };
}
