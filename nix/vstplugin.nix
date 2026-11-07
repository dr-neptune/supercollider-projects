{ stdenv, lib, fetchurl, cmake, supercollider, libx11 }:

let
  vst3Interfaces = fetchurl {
    url = "https://codeload.github.com/steinbergmedia/vst3_pluginterfaces/tar.gz/v3.7.14_build_55";
    hash = "sha256-AUaur5Ywgn6ompSH4Du8rXF48yT9kPkWDbxM01WeiLw=";
  };
in
stdenv.mkDerivation {
  pname = "supercollider-vstplugin";
  version = "0.6.2";
  src = fetchurl {
    name = "vstplugin-0.6.2.tar.gz";
    url = "https://codeload.github.com/Spacechild1/vstplugin/tar.gz/v0.6.2";
    hash = "sha256-YUwV/D8D+WWk5NmEPNBa+54VWvfD2Ri+062F4vhMamo=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ libx11 ];
  postUnpack = ''
    mkdir -p "$sourceRoot/vst/VST_SDK/VST3_SDK/pluginterfaces"
    tar -xf ${vst3Interfaces} --strip-components=1 \
      -C "$sourceRoot/vst/VST_SDK/VST3_SDK/pluginterfaces"
  '';
  cmakeFlags = [
    "-DPD=OFF"
    "-DTESTSUITE=OFF"
    "-DVST2=OFF"
    "-DWINE=OFF"
    "-DSC_INCLUDEDIR=${supercollider}/include/SuperCollider"
    "-DSC_INSTALLDIR=${placeholder "out"}/share/SuperCollider/Extensions"
  ];
  enableParallelBuilding = true;
  postInstall = ''
    install -Dm644 ../vst/VST_SDK/VST3_SDK/pluginterfaces/LICENSE.txt \
      "$out/share/licenses/supercollider-vstplugin/VST3-SDK.txt"
  '';
  meta = {
    description = "VST3 instrument and effect hosting for SuperCollider";
    homepage = "https://github.com/Spacechild1/vstplugin";
    license = [ lib.licenses.bsd3 lib.licenses.gpl3Only ];
    platforms = lib.platforms.linux;
  };
}
