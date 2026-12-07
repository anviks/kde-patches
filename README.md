## Caution
The code in this repo is written by a clanker (Claude Opus 5.5), so use it at your own risk

## Background
I (and many other people) find it incredibly annoying that input components/widgets like sliders and dropdowns change their values when a user hovers over them and scrolls.
None of the times I've scrolled to change a dropdown's value has been intentional.
It's unbelievably frustrating to always have to remember to be careful when scrolling in one of the default KDE apps (System Settings, KWrite, Discover, Dolphin, and much more).
I'd call that behaviour quite unique to KDE, since I've almost never seen that feature in any other software,
which is why I find it disgraceful that such behaviour cannot be configured or turned off.
People have opened discussions, issues and pull requests about this for nearly a decade (maybe even more), but they've all been closed,
ignored or forgotten about for one reason or another. Thus I've decided to stop hoping for an upstream fix, take it into my own (or rather, the clanker's) hands, and fix it for myself once and for all.

## What's here

| Directory | Fixes | Applies to |
|---|---|---|
| [qqc2-nowheel](qqc2-nowheel) | A patch for KDE's qqc2-desktop-style | QML/Kirigami apps: System Settings, Discover, ... |
| [breeze-nowheel](breeze-nowheel) | A Qt widget style that wraps Breeze | QtWidgets apps: Dolphin, KWrite, Kate, ... |

You'll probably want both. Plasma's own panel and widgets (e.g. the volume applet) aren't affected and keep working with the wheel.

The patches themselves work on any distro:
- `qqc2-nowheel/nowheel-prep.sh` is a plain shell script that you run inside the unpacked qqc2-desktop-style source before building it.
- `breeze-nowheel` is a regular CMake project that only needs Qt 6.

Ready-made install steps are included for **Fedora** (see each directory's README) and **NixOS** (below).
On other distros, build them with your distro's usual packaging tools.

## NixOS

Add the flake as an input and import the module:

```nix
# flake.nix
inputs.kde-patches = {
  url = "github:anviks/kde-patches";
  inputs.nixpkgs.follows = "nixpkgs";
};

# in your nixosSystem modules
inputs.kde-patches.nixosModules.default
{
  kde-nowheel.qml.enable = true;     # patched QML controls (qqc2-desktop-style)
  kde-nowheel.widgets.enable = true; # installs the BreezeNoWheel style
}
```

Then select the widget style, either in System Settings → Colors & Themes → Application Style, or with [plasma-manager](https://github.com/nix-community/plasma-manager):

```nix
programs.plasma.workspace.widgetStyle = "BreezeNoWheel";
```

The module builds with your system's own nixpkgs, so the plugin always matches the Qt version your apps use.
When nixpkgs updates qqc2-desktop-style, the patch is applied again automatically on the next rebuild.
If KDE ever changes the code so the patch no longer fits, the build fails with a clear message instead of producing a broken package.

### How the QML patch gets into the system

Nixpkgs builds each KDE app against its own copy of qqc2-desktop-style, so installing a patched copy next to it does nothing.
`kde-nowheel.qml.method` picks how the patch reaches the apps:

- `"style"` (default): installs a small extra Qt Quick Controls style, `org.kde.desktop.nowheel`, and selects it by setting `QT_QUICK_CONTROLS_STYLE`.
  The style holds only the patched controls (ComboBox, SpinBox, Slider) and falls back to the regular `org.kde.desktop` style for everything else.
  KDE's platform theme only picks `org.kde.desktop` when no style is set, so KDE apps use this one instead.
  It builds in seconds and nothing else is rebuilt or changed. You need to log out and back in once for the variable to take effect.
- `"replace"`: builds only qqc2-desktop-style, then swaps it into the finished system with `system.replaceDependencies`.
  **Not recommended.** The swap rewrites store paths as plain bytes, so it misses paths that programs keep as UTF-16 strings (Qt's `QStringLiteral`).
  Those keep pointing at the old, unpatched packages. One example: Plasma's logout runs the old session saver, KWin rejects it, and apps stop being restored at login.
- `"overlay"`: replaces it in the `kdePackages` package set. Correct, but every KDE package that depends on it is rebuilt locally, which can take hours.

With `"style"`, `QT_QUICK_CONTROLS_STYLE` is set for the whole session. Qt apps that use Qt Quick Controls and aren't from KDE get the KDE style too, which the KDE platform theme already gives them in a Plasma session.

### Without the module

The flake also provides:
- `packages.<system>.breeze-nowheel`, `packages.<system>.qqc2-nowheel-style` and `packages.<system>.qqc2-desktop-style-nowheel`
- `overlays.default`: adds `pkgs.breeze-nowheel`, `pkgs.qqc2-nowheel-style` and `pkgs.qqc2-desktop-style-nowheel` and changes nothing else
- `overlays.qqc2-scope`: replaces `kdePackages.qqc2-desktop-style` (same as `method = "overlay"`)

Flatpak apps bring their own Qt and KDE libraries, so neither fix reaches them, on any distro.
