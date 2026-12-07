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
        the patched QML controls, so dropdowns, spinboxes and sliders in
        QML apps (System Settings, Discover, other Kirigami apps) don't change
        value when you scroll over them
      '';

      method = lib.mkOption {
        type = lib.types.enum [
          "style"
          "replace"
          "overlay"
        ];
        default = "style";
        description = ''
          How the patched controls get into the system.

          - `style`: install a small extra Qt Quick Controls style,
            `org.kde.desktop.nowheel`, that holds only the patched controls and
            falls back to `org.kde.desktop` for the rest, and select it with
            `QT_QUICK_CONTROLS_STYLE`. Builds in seconds, nothing else is
            rebuilt or changed.
          - `replace`: build only qqc2-desktop-style and swap it into the
            finished system with `system.replaceDependencies`. Breaks store
            paths that packages keep as UTF-16 strings, which the swap can't
            see. Plasma's logout session save is one of them, so apps stop
            being restored at login. Not recommended.
          - `overlay`: override it in the `kdePackages` scope. Correct, but
            every KDE package that depends on it is rebuilt locally, which
            takes a long time.
        '';
      };

      stylePackage = lib.mkOption {
        type = lib.types.package;
        default = pkgs.callPackage ./qqc2-nowheel-style.nix { };
        defaultText = lib.literalExpression "pkgs.callPackage ./qqc2-nowheel-style.nix { }";
        description = "The org.kde.desktop.nowheel style package, used when `method` is `style`.";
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
    (lib.mkIf (cfg.qml.enable && cfg.qml.method == "style") {
      environment.systemPackages = [ cfg.qml.stylePackage ];
      # KDE's platform theme only forces org.kde.desktop when no style is set.
      environment.sessionVariables.QT_QUICK_CONTROLS_STYLE = "org.kde.desktop.nowheel";
    })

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
