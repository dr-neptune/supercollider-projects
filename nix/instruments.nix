{ runCommand, fetchurl, python3, surge-xt }:

let
  guitar = fetchurl {
    name = "shinyguitar.tar.gz";
    url = "https://codeload.github.com/sfzinstruments/karoryfer.shinyguitar/tar.gz/57243cca85277dbcc120ce17c6178032f93c80f3";
    hash = "sha256-+duXNopXfA3idm/oY1J56lgPj0bktJb3Ih6OEzbibmo=";
  };
  bass = fetchurl {
    name = "fashionbass.tar.gz";
    url = "https://codeload.github.com/sfzinstruments/karoryfer.fashionbass/tar.gz/0703973b300a6bacb837602be9b588ab64732a72";
    hash = "sha256-tNC14YpttXet2bawOIObBPEVoop2QsYzcSqCiOOdDIw=";
  };
  piano = fetchurl {
    name = "salamander-piano.tar.gz";
    url = "https://codeload.github.com/sfzinstruments/SalamanderGrandPiano/tar.gz/3382bf9496bba2486f5ab0de55a264d1dfc38404";
    hash = "sha256-82vvhGMgZzh5CboDBk2u5uga/eo/k1JsTuVqIuEmE7o=";
  };
  samples = runCommand "same-way-home-samples" { } ''
    mkdir -p "$out/"{guitar,bass,piano}
    tar -xf ${guitar} --strip-components=1 -C "$out/guitar"
    tar -xf ${bass} --strip-components=1 -C "$out/bass"
    tar -xf ${piano} --strip-components=1 -C "$out/piano"
  '';
in
runCommand "same-way-home-instruments" {
  nativeBuildInputs = [ python3 ];
} ''
  python ${./make-presets.py} "$out/presets" \
    "${samples}/guitar" "${samples}/bass" "${samples}/piano" \
    "${surge-xt}/share/surge-xt"
''
