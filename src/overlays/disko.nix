inputs: _: prev:
prev.lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
  disko = inputs.disko.packages.${prev.stdenv.hostPlatform.system}.disko;
}
