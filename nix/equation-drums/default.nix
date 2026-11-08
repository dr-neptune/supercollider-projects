{ stdenv, supercollider }:
stdenv.mkDerivation {
  pname = "sc-equation-drums";
  version = "1";
  src = ./.;
  dontConfigure = true;
  buildPhase = ''
    inc=${supercollider}/include/SuperCollider
    $CXX -std=c++17 -O3 -fPIC -shared -I"$inc/plugin_interface" -I"$inc/common" \
      EquationDrums.cpp -o EquationDrums.so
  '';
  installPhase = ''
    install -Dm755 EquationDrums.so "$out/lib/SuperCollider/plugins/EquationDrums.so"
    install -Dm644 EquationDrums.sc "$out/share/SuperCollider/Extensions/EquationDrums.sc"
  '';
}
