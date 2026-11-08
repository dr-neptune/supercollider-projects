{ lib, stdenvNoCC, fetchurl, unzip, symlinkJoin, makeWrapper, coreutils, openutau, callPackage }:
let
  installEzv = callPackage ./install-ezv.nix { };
  hanami = stdenvNoCC.mkDerivation {
    pname = "hoshino-hanami-dancing-fae";
    version = "3.0-beta";
    src = fetchurl {
      url = "https://github.com/lottev1991/LotteV-Voicebank-Update-Repo/releases/download/v0.0.1b-hnmu/Hoshino.Hanami.-Dancing.Fae-.English.X-SAMPA.CVVC.-FINALE-.BETA.zip";
      hash = "sha256-VRc80+qXJA8OwzxK1gKkaPlnNySaqdeg5dCmojlRY0s=";
    };
    nativeBuildInputs = [ unzip ];
    sourceRoot = "Hoshino Hanami -Dancing Fae- English X-SAMPA CVVC -FINALE-";
    dontBuild = true;
    installPhase = ''
      mkdir -p "$out"
      cp -R . "$out/"
      # Correct a bonus phrase's filename without modifying any recordings.
      sed -i 's/^4_Four.wav=/4_Fou+r.wav=/' "$out/00-VoiceBits/oto.ini"
      # OpenUtau's generated defaults prevent a misleading first-load error.
      cp ${./hanami-en-xsampa.yaml} "$out/en-xsampa.yaml"
    '';
  };
  hanamiNeural = stdenvNoCC.mkDerivation {
    pname = "hoshino-hanami-lovesong-diffsinger";
    version = "0.2-beta";
    src = fetchurl {
      url = "https://github.com/lottev1991/LotteV-Voicebank-Update-Repo/releases/download/v0.0.2b/Hoshino.Hanami.-LoveSong-.AI.For.DiffSinger.Beta2.zip";
      hash = "sha256-EwrATrv0PDrRPYCjqa6HydeyRfiL8/+JWp6Y/XhBWnQ=";
    };
    nativeBuildInputs = [ unzip ];
    sourceRoot = "Hoshino Hanami -LoveSong- AI For DiffSinger [Beta2]";
    dontBuild = true;
    installPhase = ''
      mkdir -p "$out"
      cp -R . "$out/"
      # Use the separately installed EZv decoder. The original decoder's
      # non-commercial model is omitted; the voice and pitch models are intact.
      rm -rf "$out/dsvocoder"
      sed -i 's/^vocoder:.*/vocoder: ezv_for_diffsinger/' "$out/dsconfig.yaml"
    '';
  };
in symlinkJoin {
  name = "openutau-same-way-home-${openutau.version}";
  paths = [ openutau installEzv ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    wrapProgram "$out/bin/OpenUtau" --prefix PATH : ${lib.makeBinPath [ coreutils ]} --run '
      singer_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/OpenUtau/Singers/Hoshino Hanami -Dancing Fae- English X-SAMPA CVVC -FINALE-"
      if [ ! -e "$singer_dir" ]; then
        mkdir -p "$singer_dir"
        cp -R ${hanami}/. "$singer_dir/"
        chmod -R u+w "$singer_dir"
      fi
      singer_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/OpenUtau/Singers/Hoshino Hanami -LoveSong- AI For DiffSinger [Beta2]"
      if [ ! -e "$singer_dir" ]; then
        mkdir -p "$singer_dir"
        cp -R ${hanamiNeural}/. "$singer_dir/"
        chmod -R u+w "$singer_dir"
      fi
      ${installEzv}/bin/swh-install-ezv
    '
  '';
  passthru.voicebank = hanami;
  passthru.diffSingerVoicebank = hanamiNeural;
  meta = {
    description = "OpenUtau with Hoshino Hanami's classic and neural voices for Same Way Home";
    inherit (openutau.meta) platforms;
  };
}
