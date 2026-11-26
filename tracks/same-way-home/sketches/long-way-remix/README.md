# Same Way Home — Long Way remix

A complete 128-bar remix at 116 BPM, written on November 14, 2026 under the user's broad artistic license. Written music lasts 4:24.83. The stereo recording lasts 4:36.95 with its release.

The A–E–D identity moves between close piano, the AM lead and bass-linked electronic percussion. A new F–E–D melody develops in the quieter middle, then returns an octave higher. Vocal grains appear at selected transitions. The four existing sung performances retain their original timing inside the source recordings. Their new entrances are around 0:25, 1:07, 3:21 and 4:14.

The first hook enters around 0:17, the fractured reply at 0:50, the close room at 1:06, the contrasting middle at 2:12 and the final return at 3:02. These form, placement and balance decisions are new listening proposals. The user's response will determine musical acceptance.

## Play and edit

Open `score.scd` in a saved Emacs buffer and use the project restart shortcut, `C-c r`. `C-c C-s` stops. Direct playback also works through the project launcher.

```sh
./bin/sclang tracks/same-way-home/sketches/long-way-remix/score.scd
```

`form.scd` contains the complete arrangement. `voices.scd` contains the remix timbres and effects. `score.scd` supplies the sung cues, signal routing and shared live/offline performance. The existing round-bass and synthetic-drum definitions supply the rhythm section.

`SWR_START_BAR` and `SWR_BAR_COUNT` select whole bars within 1–128. A selected passage reconstructs sustained notes at its start and initializes fresh effects. For exact transition context, cut the full recording. `SWR_SCORE_OSC` enables offline score export.

## Reproduce a recording

Use Python with NumPy and SciPy from the existing project environment. The renderer uses the shared `tools/studio/runtime.py` process supervision. Supply a fresh take directory. Each stage retains its diagnostics.

```sh
python tracks/same-way-home/sketches/long-way-remix/render.py prepare --work /tmp/swh-long-way-take
python tracks/same-way-home/sketches/long-way-remix/render.py capture --work /tmp/swh-long-way-take
python tracks/same-way-home/sketches/long-way-remix/render.py lifecycle --work /tmp/swh-long-way-take
python tracks/same-way-home/sketches/long-way-remix/render.py finish --work /tmp/swh-long-way-take
```

While working in the isolated remix checkout, append `--project /home/neptune/Documents/supercollider` to each command to select the current launcher and studio runtime helper. The same four stages are available together as `all`. Add `--start-bar 9 --bars 8` to preparation for a short pass.

The delivered take is in `tracks/same-way-home/renders/long-way-remix-final/`. It retains the frozen score, sources, compiled OSC, compiler/server logs, full WAV, MP3, live-test recording and verification records. `verification.json` beside this document records the delivered result and source hashes.

## Sources and credits

- Hoshino Hanami / LoveSong AI for DiffSinger Beta2, voice provider Lotte V. Existing performances were generated with OpenUtau 0.1.565, an 80% Nectar / 20% Root blend, and the EZv 2.0.0 decoder. Voice-model credit and commercial-song terms are recorded in `../../samples/same-way-home-diffsinger.json`. The model uses CC BY 4.0. EZv is separately installed freeware with royalty-free commercial rendered-audio permission. Its executable and model are external dependencies of the historical source generation.
- Salamander Grand Piano by Alexander Holm, CC BY 3.0. The existing stereo D5 recording at `../../samples/tape/global-piano-d5.wav` supplies the piano. Its fixed input calibration is 3.055936 before note gain. Additional processing, pitch changes and arrangement are described in the source.
- Native AM, round-bass and synthetic-percussion material comes from this SuperCollider project. The remix uses the existing pinned runtime and source recordings.

## Verification scope

Language checks cover the complete form, event bounds, D-natural-minor bass material, 277 matched bass/kick onsets, repeatable arrangement generation, sung windows, the hinge rest, melodic recurrence and final note placement. Offline checks cover the complete rendered file, duration, channel count, finite samples, headroom and ending. Live checks exercise startup cancellation, interruption with allocated buffers, invalid-range handling, reloading during vocals, explicit stop, emergency stop, repeated emergency stop and natural completion on a dedicated server. These checks use the project interpreter. Interactive Emacs keypresses are outside the new verification scope.

The first two short passes and the first full draft informed the level revision. The final master gain is 3.45, piano event gain is multiplied by 1.35 and pad event gain by 1.2. The shared score applies these gains to live and offline playback.
