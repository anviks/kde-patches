# Breeze-NoWheel

A Qt widget style that looks exactly like Breeze, but the mouse wheel no longer
changes dropdowns or spinboxes. Over those controls the wheel scrolls the page
instead. Sliders inside scrolling pages get the same treatment, while standalone
sliders (like a volume slider in a toolbar) keep working with the wheel.

Applies to QtWidgets apps only. QML/Qt Quick pages (much of System Settings) and
Flatpak apps are unaffected.

## Install

### NixOS

Use the flake's NixOS module (`kde-nowheel.widgets.enable = true;`), see the
[main README](../README.md#nixos). Then turn it on as described below.

### Fedora

    sudo dnf install cmake gcc-c++ qt6-qtbase-devel
    cd breeze-nowheel
    cmake -B build
    cmake --build build
    sudo cmake --install build

The plugin lands in /usr/lib64/qt6/plugins/styles/libbreezenowheel.so.

### Other distros

Install CMake, a C++ compiler and the Qt 6 development files, then use the same
commands as for Fedora. If the plugin doesn't end up in Qt's plugin directory,
give the directory yourself, e.g.
`cmake -B build -DSTYLE_PLUGIN_DIR=/usr/lib/qt6/plugins/styles`.

## Turn it on

System Settings → Colors & Themes → Application Style → choose "BreezeNoWheel".

On NixOS with [plasma-manager](https://github.com/nix-community/plasma-manager):

    programs.plasma.workspace.widgetStyle = "BreezeNoWheel";

Or from a terminal:

    kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle BreezeNoWheel

Already-open apps need to be restarted (or log out and back in).

## Options (environment variables)

- NOWHEEL_ALLOW_FOCUSED=1: allow the wheel to change a control after you've
  clicked it.
- NOWHEEL_BASE_STYLE=Fusion: wrap a style other than Breeze.

To set one for your whole Plasma session, put it in a script such as
~/.config/plasma-workspace/env/nowheel.sh:

    export NOWHEEL_ALLOW_FOCUSED=1

On NixOS you can use `environment.sessionVariables.NOWHEEL_ALLOW_FOCUSED = "1";`
instead.

## Uninstall

Switch Application Style back to Breeze, then:

- NixOS: set `kde-nowheel.widgets.enable = false;` and rebuild.
- Fedora: `sudo rm /usr/lib64/qt6/plugins/styles/libbreezenowheel.so`

## After Qt updates

On NixOS it's rebuilt automatically against the new Qt. On other distros it
normally keeps working, since it only uses Qt's public plugin API. If it ever
disappears from the style list after a big Qt upgrade, rebuild it:

    rm -rf build && cmake -B build && cmake --build build && sudo cmake --install build
