# Same Way Home

EP opener at 116 BPM. [score.scd](score.scd) is the current 120-bar arrangement, with an AM lead, round synth bass, synthetic drums, and LoveSong DiffSinger vocals. `SWH_LEAD_VOICE=guitar` selects the guitar version for comparison.

From the repository root:

```sh
./bin/sclang tracks/same-way-home/score.scd
```

## Files

- `parts/`: form, vocal layers, drum patterns, and supporting material.
- `sketches/`: listening previews and alternative arrangements.
- `samples/`: source audio, credits, generation settings, and experiment evidence.
- `renders/`: full recordings and short listening passes; generated audio is ignored by Git.
- `openutau/`, `reaper/`, `sooperlooper/`: editable native sessions.
- `visuals/`: the train-window visual experiment.
- `docs/`: arrangement plans, AM notes, and [earlier production notes](docs/production-notes.md).

Shared synthesis lives in [instruments/](../../instruments/). The `swh` SynthDef names are retained so existing arrangements keep the same sound and controls.

## Full recording

Use a fresh, absolute work directory and run these stages from the repository root. Capture takes about 4½ minutes and uses a private audio runtime.

```sh
python3 bin/render-same-way-home prepare --work /tmp/swh-new-take
python3 bin/render-same-way-home capture --work /tmp/swh-new-take
python3 bin/render-same-way-home lifecycle --work /tmp/swh-new-take
python3 bin/render-same-way-home finish --work /tmp/swh-new-take
```

The tool requires the project Nix environment, PipeWire, Emacs, and Python with NumPy and SciPy. It writes checked WAV/MP3 recordings and excerpts to `tracks/same-way-home/renders/`, with evidence in `samples/`. Use a new work directory for each take. Short vocal exports are described in [AGENTS.md](../../AGENTS.md).

## Vocal editing and credits

```sh
nix develop path:. -c OpenUtau tracks/same-way-home/openutau/same-way-home-diffsinger.ustx
```

Voice: **Hoshino Hanami / Lotte V**, LoveSong DiffSinger, 80% Nectar / 20% Root. Decoder: **EZv / TABI**. The launcher installs the pinned voicebank and verifies the decoder download. Keep the [voicebank terms](https://lottev.moe/utau/voicebank-license/), [decoder license](https://github.com/matax2bi/ezv-for-diffsinger/blob/main/LICENSE.txt), bundled voicebank notices, and sample provenance with any derived work. Earlier ROT and ElevenLabs takes retain their own credits and conditions in `samples/` and the production notes.

Experiment history and listening feedback are tracked in [KOL-13](https://linear.app/kolmogorov/issue/KOL-13/shape-the-ep-opener-same-way-home). Historical evidence keeps its original source paths and hashes; [the migration map](../../docs/path-migrations.json) resolves those paths after the folder refactor.
