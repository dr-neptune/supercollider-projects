{
  description = "SuperCollider studio with SC3, VST3 instruments, and the Copper Current renderer";

  inputs.nixpkgs.url = "https://codeload.github.com/NixOS/nixpkgs/tar.gz/085af13c1607f4f73ab1e7a51071faf6577a7e87";
  inputs.bjorklund = {
    url = "github:redFrik/Bjorklund";
    flake = false;
  };

  outputs = { nixpkgs, bjorklund, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      pkgsFor = system: import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = package:
          nixpkgs.lib.getName package == "reaper";
      };
      packagesFor = system:
        let
          pkgs = pkgsFor system;
          sc3Plugins = pkgs.supercolliderPlugins.sc3-plugins;
          flucoma = if system == "x86_64-linux"
            then pkgs.callPackage ./nix/flucoma.nix { } else null;
          vstPlugin = pkgs.callPackage ./nix/vstplugin.nix { };
          equationDrums = pkgs.callPackage ./nix/equation-drums { };
          instruments = pkgs.callPackage ./nix/instruments.nix { };
          latticeBloomSounds = pkgs.callPackage ./nix/lattice-bloom-sounds.nix { };
          drums = pkgs.callPackage ./nix/drums.nix { };
          openutau = pkgs.callPackage ./nix/openutau.nix { };
          orca = pkgs.callPackage ./nix/orca { };
          orcaSession = pkgs.writeShellScriptBin "orca-session" ''
            export LB_ORCA_BIN="${orca}/bin/orca"
            export LB_SCLANG_BIN="${studio}/bin/sclang"
            export LB_PW_JACK_BIN="${pkgs.pipewire.jack}/bin/pw-jack"
            export LB_PIPEWIRE_BIN="${pkgs.pipewire}/bin/pipewire"
            exec ${pkgs.python3}/bin/python3 ${./tools/orca-session/session.py} "$@"
          '';
          sfizz = pkgs.sfizz-ui.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ./nix/sfizz-thread-priority.patch ];
          });
          studio = pkgs.symlinkJoin {
            name = "supercollider-studio-${pkgs.supercollider_scel.version}";
            paths = [ pkgs.supercollider_scel ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
              for exe in "$out"/bin/*; do
                wrapProgram "$exe" \
                  --prefix PATH : "$out/bin" \
                  --prefix SC_PLUGIN_PATH : "${sc3Plugins}/lib/SuperCollider/plugins:${vstPlugin}/share/SuperCollider/Extensions/VSTPlugin/plugins:${equationDrums}/lib/SuperCollider/plugins${pkgs.lib.optionalString (flucoma != null) ":${flucoma}/lib/SuperCollider/plugins"}" \
                  --set SWH_INSTRUMENTS "${instruments}/presets" \
                  --set SWH_DRUMS "${drums}" \
                  --set SWH_SURGE_VST "${pkgs.surge-xt}/lib/vst3" \
                  --set SWH_SFIZZ_VST "${sfizz}/lib/vst3" \
                  --set SWH_CHOWPHASER_VST "${pkgs.chow-phaser}/lib/vst3" \
                  --set SWH_CHOWTAPE_VST "${if system == "x86_64-linux" then "${pkgs.chow-tape-model}/lib/vst3" else ""}" \
                  --set SWH_SOOPERLOOPER_BIN "${pkgs.sooperlooper}/bin/sooperlooper"
              done
              # The interpreter already loads SCEL. Add the instrument extensions.
              wrapProgram "$out/bin/sclang" \
                --add-flags "${pkgs.lib.optionalString (flucoma != null) "--include-path ${flucoma}/share/SuperCollider/Extensions"}" \
                --add-flags "--include-path ${equationDrums}/share/SuperCollider/Extensions" \
                --add-flags "--include-path ${sc3Plugins}/share/SuperCollider/Extensions" \
                --add-flags "--include-path ${vstPlugin}/share/SuperCollider/Extensions"
            '';
          };
          languageConfig = pkgs.writeText "copper-sclang.yaml" ''
            includePaths:
              - ${bjorklund}
          '';
        in {
          inherit studio instruments drums vstPlugin openutau orca;
          lattice-bloom-sounds = latticeBloomSounds;
          lattice-bloom-harp = pkgs.callPackage ./nix/lattice-bloom-harp.nix { };
          the-day-doubles-back-vibraphone = pkgs.callPackage ./nix/the-day-doubles-back-vibraphone.nix { };
          orca-session = orcaSession;
          inherit (pkgs) rubberband reaper chow-phaser sooperlooper;
          sclang = pkgs.writeShellScriptBin "sclang" ''
            export PATH="${studio}/bin:$PATH"
            if [ -z "''${PIPEWIRE_PROPS:-}" ]; then
              export PIPEWIRE_PROPS='{ jack.default-as-system = true }'
            fi
            exec ${pkgs.pipewire.jack}/bin/pw-jack ${studio}/bin/sclang "$@"
          '';
          default = pkgs.runCommand "copper-current" {
            nativeBuildInputs = [ pkgs.supercollider pkgs.ffmpeg ];
          } ''
            export XDG_CONFIG_HOME="$TMPDIR/config" XDG_DATA_HOME="$TMPDIR/data"
            export XDG_RUNTIME_DIR="$TMPDIR/runtime" QT_QPA_PLATFORM=offscreen
            export XDG_CACHE_HOME="$TMPDIR/cache"
            export FONTCONFIG_FILE="${pkgs.fontconfig.out}/etc/fonts/fonts.conf"
            mkdir -m 700 -p "$XDG_RUNTIME_DIR" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"

            export COPPER_SCORE_OSC="$TMPDIR/copper.osc"
            timeout 60 sclang -l ${languageConfig} -D ${./tracks/copper-current/score.scd}
            scsynth -N "$COPPER_SCORE_OSC" _ copper.wav 48000 WAV float -i 0 -o 2 -D 0 -V -1
            mkdir -p "$out"
            ffmpeg -v error -i copper.wav -af volume=5dB -c:a libmp3lame -q:a 2 \
              -metadata title="Copper Current" "$out/copper-current.mp3"
          '';
        } // pkgs.lib.optionalAttrs (system == "x86_64-linux") {
          inherit flucoma;
          inherit (pkgs) chow-tape-model;
        };
    in {
      packages = nixpkgs.lib.genAttrs systems packagesFor;
      devShells = nixpkgs.lib.genAttrs systems (system:
        let pkgs = pkgsFor system;
        in {
          default = pkgs.mkShell {
            packages = [
              (packagesFor system).studio
              pkgs.pipewire.jack
              pkgs.rubberband
              pkgs.reaper
              pkgs.chow-phaser
              pkgs.sooperlooper
              (packagesFor system).openutau
              (packagesFor system).orca
              pkgs.nodejs
            ] ++ pkgs.lib.optionals (system == "x86_64-linux") [ pkgs.chow-tape-model ];
            PIPEWIRE_PROPS = "{ jack.default-as-system = true }";
          };
        });
    };
}
