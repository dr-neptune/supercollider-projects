{ stdenvNoCC, fetchurl, python3 }:
stdenvNoCC.mkDerivation {
  pname = "same-way-home-virtuosity-drums";
  version = "2026-11-07";
  src = fetchurl {
    name = "virtuosity-drums.tar.gz";
    url = "https://codeload.github.com/sfzinstruments/virtuosity_drums/tar.gz/9f04cf9a734527edfbb0a4eee1f674e45bbf71bc";
    sha256 = "0rnfvyj3j8x88ycqwdl06s82bfl8ri2n5an1jajsh4p989ps8fw3";
  };
  nativeBuildInputs = [ (python3.withPackages (p: [ p.numpy p.soundfile ])) ];
  dontBuild = true;
  installPhase = ''
    mkdir -p "$out/library"
    cp -R . "$out/library/"
    python ${./make-drum-samples.py} "$out/library" "$out/kit"
  '';
}
