{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    millennium.url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland.url = "github:hyprwm/Hyprland/efb50993780079460b0cbed1363e2166a2de1d9f9";
  };

  outputs = { self, nixpkgs, spicetify-nix, millennium, home-manager, ... }@inputs:
    let
      # Helper function to build any Host + Rice combination cleanly
      mkSystem = { hostPath, isLaptop, rice ? "default" }:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";

          specialArgs = {
            inherit inputs isLaptop rice;
          };

          modules = [
            hostPath
            {
              nixpkgs.overlays = [
                millennium.overlays.default
              ];
            }
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";

                extraSpecialArgs = {
                  inherit inputs isLaptop rice;
                };

                users.tmajig = import ./main.nix;
              };
            }
          ];
        };
    in
    {
      nixosConfigurations = {
  # Desktop PC
        desktop = mkSystem {
    hostPath = ./hosts/desktop/configuration.nix;
    isLaptop = false;
    rice = "default";
  };

  # ThinkPad E485
     thinkpad = mkSystem {
        hostPath = ./hosts/thinkpad/configuration.nix;
        isLaptop = true;
        rice = "default";
      };
    };
  };
}
