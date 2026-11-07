{
  description = "Render Copper Current with SuperCollider and the Bjorklund Quark";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/550e11f27ba790351d390d9eca3b80ad0f0254e7";
  inputs.bjorklund = {
    url = "github:redFrik/Bjorklund";
    flake = false;
  };

  outputs = { nixpkgs, bjorklund, ... }:
    let
      packagesFor = system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          languageConfig = pkgs.writeText "copper-sclang.yaml" ''
            includePaths:
              - ${bjorklund}
          '';
        in {
          default = pkgs.runCommand "copper-current" {
            nativeBuildInputs = [ pkgs.supercollider pkgs.ffmpeg ];
          } ''
            export XDG_CONFIG_HOME="$TMPDIR/config" XDG_DATA_HOME="$TMPDIR/data"
            export XDG_RUNTIME_DIR="$TMPDIR/runtime" QT_QPA_PLATFORM=offscreen
            export XDG_CACHE_HOME="$TMPDIR/cache"
            export FONTCONFIG_FILE="${pkgs.fontconfig.out}/etc/fonts/fonts.conf"
            mkdir -m 700 -p "$XDG_RUNTIME_DIR" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"

            export COPPER_SCORE_OSC="$TMPDIR/copper.osc"
            timeout 60 sclang -l ${languageConfig} -D ${./pieces/copper-current.scd}
            scsynth -N "$COPPER_SCORE_OSC" _ copper.wav 48000 WAV float -i 0 -o 2 -D 0 -V -1
            mkdir -p "$out"
            ffmpeg -v error -i copper.wav -af volume=5dB -c:a libmp3lame -q:a 2 \
              -metadata title="Copper Current" "$out/copper-current.mp3"
          '';
        };
    in {
      packages = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] packagesFor;
    };
}
