{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kde-nowheel;
  patchQqc2 = import ./qqc2-desktop-style-nowheel.nix;
in
{
  options.kde-nowheel = {
    qml = {
      enable = lib.mkEnableOption ''
        the patched qqc2-desktop-style, so dropdowns, spinboxes and sliders in
        QML apps (System Settings, Discover, other Kirigami apps) don't change
        value when you scroll over them
      '';

      method = lib.mkOption {
        type = lib.types.enum [
          "replace"
          "overlay"
        ];
        default = "replace";
        description = ''
          How the patched package gets into the system.

          - `replace`: build only qqc2-desktop-style and swap it into the
            finished system with `system.replaceDependencies`. Fast, nothing
            else is rebuilt.
          - `overlay`: override it in the `kdePackages` scope. Cleaner, but
            every KDE package that depends on it is rebuilt locally, which
            takes a long time.
        '';
      };
    };

    widgets = {
      enable = lib.mkEnableOption ''
        the BreezeNoWheel Qt widget style (for QtWidgets apps such as Dolphin
        and KWrite). You still have to select it as the application style
      '';

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.callPackage ./breeze-nowheel.nix { };
        defaultText = lib.literalExpression "pkgs.callPackage ./breeze-nowheel.nix { }";
        description = "The breeze-nowheel package to install.";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.qml.enable && cfg.qml.method == "replace") {
      system.replaceDependencies.replacements = [
        {
          oldDependency = pkgs.kdePackages.qqc2-desktop-style;
          newDependency = patchQqc2 pkgs.kdePackages.qqc2-desktop-style;
        }
      ];
    })

    (lib.mkIf (cfg.qml.enable && cfg.qml.method == "overlay") {
      nixpkgs.overlays = [
        (final: prev: {
          kdePackages = prev.kdePackages.overrideScope (
            kfinal: kprev: { qqc2-desktop-style = patchQqc2 kprev.qqc2-desktop-style; }
          );
        })
      ];
    })

    (lib.mkIf cfg.widgets.enable {
      environment.systemPackages = [ cfg.widgets.package ];
    })
  ];
}
