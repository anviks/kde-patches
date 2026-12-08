# A tiny Qt Quick Controls style, org.kde.desktop.nowheel, holding only the
# controls that nowheel-prep.sh patches. Every other control falls back to the
# normal org.kde.desktop style.
#
# Nothing in qqc2-desktop-style itself is touched, so nothing else gets rebuilt
# or rewritten. Select it with QT_QUICK_CONTROLS_STYLE=org.kde.desktop.nowheel;
# KDE's platform theme only picks org.kde.desktop when no style is set.
{
  lib,
  runCommand,
  kdePackages,
}:
let
  qqc2 = kdePackages.qqc2-desktop-style;
  # Controls nowheel-prep.sh may change. Missing ones are skipped, the script
  # itself fails if the ones it needs aren't patched.
  controls = [
    "ComboBox"
    "SpinBox"
    "DoubleSpinBox"
    "Slider"
  ];
in
runCommand "qqc2-nowheel-style-${qqc2.version}"
  {
    inherit (qqc2) src;
    meta = {
      description = "Qt Quick Controls style where the mouse wheel doesn't change dropdowns, spinboxes and sliders";
      homepage = "https://github.com/anviks/kde-patches";
      platforms = lib.platforms.linux;
    };
  }
  ''
    unpackPhase
    cd "$sourceRoot"
    sh ${../qqc2-nowheel/nowheel-prep.sh}

    out_dir=$out/lib/qt-6/qml/org/kde/desktop/nowheel
    mkdir -p "$out_dir"

    {
      echo "module org.kde.desktop.nowheel"
      # Every control not listed below comes from the regular KDE style.
      echo "import org.kde.desktop auto"
    } > "$out_dir/qmldir"

    for c in ${lib.escapeShellArgs controls}; do
      f=org.kde.desktop/$c.qml
      [ -f "$f" ] || continue
      grep -q nowheel "$f" || { echo "nowheel: $f has no nowheel change" >&2; exit 1; }
      # In their original folder these files use sibling controls (Menu,
      # MenuItem, ...) without a prefix. Import that folder's module explicitly,
      # first, so it keeps the same low priority the implicit import had.
      awk '!done && /^import / { print "import org.kde.desktop"; done = 1 } { print }' \
        "$f" > "$out_dir/$c.qml"
      echo "$c 1.0 $c.qml" >> "$out_dir/qmldir"
    done

    # Kirigami picks its platform plugin (which feeds the color scheme, units
    # etc. to QML apps) by looking for a file in kf6/kirigami/platform whose
    # name contains the style name. "org.kde.desktop.so" doesn't contain
    # "org.kde.desktop.nowheel", so without this Kirigami falls back to its
    # built-in light colors and ignores the user's color scheme.
    platform_dir=$out/lib/qt-6/plugins/kf6/kirigami/platform
    mkdir -p "$platform_dir"
    ln -s ${qqc2}/lib/qt-6/plugins/kf6/kirigami/platform/org.kde.desktop.so \
      "$platform_dir/org.kde.desktop.nowheel.so"
  ''
