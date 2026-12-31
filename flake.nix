{
  description = "Watchtower Infrastructure";
  inputs = {
    ai-usagebar.url = "github:akitaonrails/ai-usagebar";
    anki-mcp-server = {
      url = "github:ankimcp/anki-mcp-server-addon";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
  };
  
  outputs =
    {
      self,
      ai-usagebar,
      anki-mcp-server,
      nixpkgs,
      home-manager,
      nix-flatpak,
      ...
    }:
    let
      sharedArgs = {
        ankiMcpServer = anki-mcp-server.packages.x86_64-linux.addon;
        aiUsagebar = ai-usagebar.packages.x86_64-linux.default;
        WT-LAPTOP-NFS-HOST = "wt-laptop.taile1ac8f.ts.net";
      };
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      homeManager = home-manager.packages.x86_64-linux.home-manager;
      desktopModules = [
        nix-flatpak.homeManagerModules.nix-flatpak
      ];
      checksFor = prefix: build:
        nixpkgs.lib.mapAttrs' (name: config: nixpkgs.lib.nameValuePair "${prefix}-${name}" (build config));
    in
    {
      homeConfigurations."vinicius@wt-laptop" = home-manager.lib.homeManagerConfiguration {
        extraSpecialArgs = sharedArgs;
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        modules = desktopModules ++ [ ./machines/wt-laptop/home.nix ];
      };
      homeConfigurations."vinicius@wt-devbox" = home-manager.lib.homeManagerConfiguration {
        extraSpecialArgs = sharedArgs;
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        modules = [ ./machines/wt-devbox/home.nix ];
      };
      homeConfigurations."vinicius@wt-devbox-gpu" = home-manager.lib.homeManagerConfiguration {
        extraSpecialArgs = sharedArgs;
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        modules = [ ./machines/wt-devbox-gpu/home.nix ];
      };
      nixosConfigurations.wt-server = nixpkgs.lib.nixosSystem {
        specialArgs = sharedArgs // { inherit desktopModules; };
        system = "x86_64-linux";
        modules = [
          ./machines/wt-server/system.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.extraSpecialArgs = sharedArgs;
            home-manager.users.vinicius = import ./machines/wt-server/home.nix;
          }
        ];
      };
      checks.x86_64-linux =
        checksFor "home" (config: config.activationPackage) self.homeConfigurations
        // checksFor "nixos" (config: config.config.system.build.toplevel) self.nixosConfigurations
        // {
          nixos-wt-server-desktop =
            self.nixosConfigurations.wt-server.config.specialisation.desktop.configuration.system.build.toplevel;
        };

      apps.x86_64-linux.home-manager = {
        type = "app";
        program = "${homeManager}/bin/home-manager";
      };

      apps.x86_64-linux.bootstrap = {
        type = "app";
        program = toString (pkgs.writeShellScript "watchtower-bootstrap" ''
          exec ${homeManager}/bin/home-manager switch --flake "path:${self.outPath}" "$@"
        '');
        meta.description = "Apply the Home Manager profile for the current user and host";
      };

      devShells.x86_64-linux.bootstrap = pkgs.mkShellNoCC {
        packages = [ homeManager ];
      };

    };
}
