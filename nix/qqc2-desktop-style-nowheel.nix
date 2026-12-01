# Takes a qqc2-desktop-style package and returns the same package with the
# nowheel change applied. The name and version stay the same, so it can be used
# with system.replaceDependencies.
qqc2-desktop-style:
qqc2-desktop-style.overrideAttrs (old: {
  postPatch = (old.postPatch or "") + ''
    sh ${../qqc2-nowheel/nowheel-prep.sh}
  '';
})
