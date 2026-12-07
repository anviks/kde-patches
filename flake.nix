{
  description = "Stop KDE dropdowns, spinboxes and sliders from changing value on scroll";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # The NixOS module uses your system's own nixpkgs, not the one pinned here,
      # so the plugin always matches the Qt version your apps use.
      nixosModules.default = ./nix/module.nix;

      overlays = {
        # Adds pkgs.breeze-nowheel, pkgs.qqc2-nowheel-style and
        # pkgs.qqc2-desktop-style-nowheel. Doesn't change anything else.
        default = final: prev: {
          breeze-nowheel = final.callPackage ./nix/breeze-nowheel.nix { };
          qqc2-nowheel-style = final.callPackage ./nix/qqc2-nowheel-style.nix { };
          qqc2-desktop-style-nowheel = import ./nix/qqc2-desktop-style-nowheel.nix prev.kdePackages.qqc2-desktop-style;
        };

        # Replaces qqc2-desktop-style in the kdePackages scope.
        # Every KDE package that depends on it is rebuilt.
        qqc2-scope = final: prev: {
          kdePackages = prev.kdePackages.overrideScope (
            kfinal: kprev: {
              qqc2-desktop-style = import ./nix/qqc2-desktop-style-nowheel.nix kprev.qqc2-desktop-style;
            }
          );
        };
      };

      packages = forAllSystems (pkgs: {
        breeze-nowheel = pkgs.callPackage ./nix/breeze-nowheel.nix { };
        qqc2-nowheel-style = pkgs.callPackage ./nix/qqc2-nowheel-style.nix { };
        qqc2-desktop-style-nowheel = import ./nix/qqc2-desktop-style-nowheel.nix pkgs.kdePackages.qqc2-desktop-style;
      });
    };
}
