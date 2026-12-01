# qqc2-nowheel

Patches KDE's qqc2-desktop-style so dropdowns, spinboxes and sliders in QML apps
(System Settings, Discover, other Kirigami apps) don't change value when you
scroll. The wheel scrolls the page instead.

Plasma's panel and widgets (e.g. the volume applet) use a different style and
keep working with the wheel.

The actual change is in `nowheel-prep.sh`, which runs inside the unpacked source
before it's built. It works on any distro. If KDE ever rewrites the relevant
code, it stops the build with a clear message instead of producing a broken
package.

## NixOS

Use the flake's NixOS module (`kde-nowheel.qml.enable = true;`), see the
[main README](../README.md#nixos). The patch is applied again automatically
whenever nixpkgs updates the package.

## Fedora

### Build and install

    cd qqc2-nowheel
    ./build-fedora.sh

It prints the install command at the end, like:

    sudo dnf install ~/rpmbuild/RPMS/x86_64/kf6-qqc2-desktop-style-6.xx.0-1.fc44.nowheel.x86_64.rpm

Then close and reopen System Settings.

### After updates

When Fedora updates kf6-qqc2-desktop-style (roughly monthly, with KDE
Frameworks), the old behavior comes back. Run ./build-fedora.sh again and
install.

### Undo

    sudo dnf distro-sync kf6-qqc2-desktop-style

## Other distros

Get the qqc2-desktop-style source matching your installed version, run
`sh /path/to/nowheel-prep.sh` from the top of the unpacked source, then build
and install it the way your distro builds packages.
