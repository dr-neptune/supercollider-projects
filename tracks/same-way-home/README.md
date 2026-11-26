# Same Way Home

**Short Return** is the album opener. The 102-bar instrumental runs 2:49 at 156 BPM. A close string call opens into a wide answer. The cascading lead and footwork give way to the quieter bridge before the last rush and downtempo coda.

Listen to the approved [WAV master](renders/short-return-v1/same-way-home-short-return.wav) or [MP3](renders/short-return-v1/same-way-home-short-return.mp3). Load [score.scd](score.scd) to play the album version. In Emacs, use `C-c r` in the saved score buffer. From the repository root, run

```sh
./bin/sclang tracks/same-way-home/score.scd
```

The album entry loads the approved [Short Return arrangement](sketches/short-return/score.scd). Set `SWE_START_BAR` and `SWE_BARS` to audition a passage, counting bars from 1. For the complete offline mix, run the following from the repository root. The output path is printed when the render finishes.

```sh
(
  set -eu
  take=$(mktemp -d)
  SWE_SCORE_OSC="$take/score.osc" QT_QPA_PLATFORM=offscreen \
    ./bin/sclang -D "$PWD/tracks/same-way-home/score.scd"
  nix --extra-experimental-features 'nix-command flakes' develop --impure \
    --file nix/runtime.nix --argstr projectRoot "$PWD" devShell -c \
    scsynth -N "$take/score.osc" _ "$take/same-way-home.wav" \
    48000 WAV float -i 0 -o 2 -m 131072 -D 0
  printf '%s\n' "$take/same-way-home.wav"
)
```

## Files

- `parts/`: form, vocal layers, drum patterns, and supporting material.
- `sketches/`: listening previews and alternative arrangements.
- `samples/`: source audio, credits, generation settings, and experiment evidence.
- `renders/`: album master, listening copy, and local listening passes. The approved album files are tracked.
- `openutau/`, `reaper/`, `sooperlooper/`: editable native sessions.
- `visuals/`: the train-window visual experiment.
- `docs/`: arrangement plans, AM notes, and [earlier production notes](docs/production-notes.md).

Shared synthesis lives in [instruments/](../../instruments/). The `swh` SynthDef names are retained so existing arrangements keep the same sound and controls.

## Earlier 120-bar arrangement

[score-120-bars.scd](score-120-bars.scd) preserves the 116 BPM arrangement with AM lead, round synth bass, synthetic drums and LoveSong DiffSinger vocals. Run `./bin/sclang tracks/same-way-home/score-120-bars.scd` to play it. `SWH_LEAD_VOICE=guitar` selects its guitar variant.

The four-stage capture and audit below use this earlier score. Use a fresh, absolute work directory and run these stages from the repository root. Capture takes about 4½ minutes and uses a private audio runtime.

```sh
python3 bin/render-same-way-home prepare --work /tmp/swh-new-take
python3 bin/render-same-way-home capture --work /tmp/swh-new-take
python3 bin/render-same-way-home lifecycle --work /tmp/swh-new-take
python3 bin/render-same-way-home finish --work /tmp/swh-new-take
```

The tool requires the project Nix environment, PipeWire, Emacs, and Python with NumPy and SciPy. It writes checked WAV/MP3 recordings and excerpts to `tracks/same-way-home/renders/`, with evidence in `samples/`. Use a new work directory for each take. Short vocal exports are described in [AGENTS.md](../../AGENTS.md).

## Historical vocal editing and credits

```sh
nix --extra-experimental-features 'nix-command flakes' develop --impure \
  --file nix/runtime.nix --argstr projectRoot "$PWD" devShell -c \
  OpenUtau tracks/same-way-home/openutau/same-way-home-diffsinger.ustx
```

Voice: **Hoshino Hanami / Lotte V**, LoveSong DiffSinger, 80% Nectar / 20% Root. Decoder: **EZv / TABI**. The launcher installs the pinned voicebank and verifies the decoder download. Keep the [voicebank terms](https://lottev.moe/utau/voicebank-license/), [decoder license](https://github.com/matax2bi/ezv-for-diffsinger/blob/main/LICENSE.txt), bundled voicebank notices, and sample provenance with any derived work. Earlier ROT and ElevenLabs takes retain their own credits and conditions in `samples/` and the production notes.

Experiment history and listening feedback are tracked in [KOL-13](https://linear.app/kolmogorov/issue/KOL-13/shape-the-ep-opener-same-way-home). Historical evidence keeps its original source paths and hashes; [the migration map](../../docs/path-migrations.json) resolves those paths after the folder refactor.
