{
  lib,
  stdenv,
  cmake,
  kdePackages,
}:
stdenv.mkDerivation {
  pname = "breeze-nowheel";
  version = "0.1.0";

  src = ../breeze-nowheel;

  nativeBuildInputs = [ cmake ];
  buildInputs = [ kdePackages.qtbase ];

  # It's only a plugin, there are no programs to wrap.
  dontWrapQtApps = true;

  cmakeFlags = [
    "-DSTYLE_PLUGIN_DIR=${placeholder "out"}/${kdePackages.qtbase.qtPluginPrefix}/styles"
  ];

  meta = {
    description = "Breeze widget style where the mouse wheel doesn't change dropdowns, spinboxes and sliders";
    homepage = "https://github.com/anviks/kde-patches";
    platforms = lib.platforms.linux;
  };
}
