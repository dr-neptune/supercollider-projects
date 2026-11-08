# Lattice Bloom

A full warm-corridor composition: **104 bars at 72 BPM**, approximately **6:04**
including the release. The user accepted the full arrangement as beautiful on November 8, 2026.
This is the preserved checkpoint before exploring fuller pad textures.
The native FluCoMa release used here requires x86-64 Linux.

The low Ab2 stays still while upper voices grow around it. Three short melodic
cells combine in nine ordered pairs. Bowed-string replies enter the gaps, high
relays take over the space of earlier echoes, and a brief Db harmonic clearing
makes room for the brighter Lydian return. The ecological idea is expressed by
shared material, complementary rests and changing attention among voices.

| Time | Bars | Region |
| --- | --- | --- |
| 0:00 | 1–8 | Seed: the accepted theme establishes the space. |
| 0:27 | 9–24 | Roots: a warm bowed body learns its rests. |
| 1:20 | 25–40 | Branches: new ordered cell pairs and register exchanges. |
| 2:14 | 41–56 | Pollination: quieter relays between the main gestures. |
| 3:07 | 57–64 | Clearing: thinner texture and Dbmaj9 over Ab. |
| 3:34 | 65–80 | Canopy: the original call returns. |
| 4:27 | 81–96 | Bloom: a wider and brighter harmonic canopy. |
| 5:20 | 97–104 | Dispersal: fragments leave an open ninth in the room. |

## Play

Open `score.scd` in Emacs with the project helper loaded and use **C-c r**.
**C-c C-s** stops playback. The native player loads the credited samples,
uses owned audio buses and groups, and supports stop/reload during loading.
It needs at least 65536 KB audio memory and 1024 wire buffers; it sets these
before boot and reports a running server that needs restarting.

This player performs the compiled native Orca material. The new score does not
install the historical desktop Orca receiver. `./bin/orca-track` deliberately
retains the earlier 116 BPM FM laboratory and original `lattice-bloom.orca`.
Its score is preserved in `sketches/native-fm-legacy.scd`. Explicit old
`LB_TRACE`, `LB_ENGINE_PATH`, `LB_OSC_PORT`, `LB_LEGACY=1` or
`LB_SETUP_ONLY=1` requests select that receiver/export contract.

## Native Orca

The new program is `bloom.orca`, built by `parts/make-bloom-orca.py` and tested
against the pinned upstream operator core by `tests/lattice-bloom-orca.mjs`.
`docs/bloom-trace.json` and `.tsv` retain the actual 1664-frame output.

`C` and `T` make the sparse attack gates; `D` and `I` advance the pair every
four bars, while `F` gates the note counter on actual attacks. `V` shares
state and `K`/`A`/`M` address the three-note cells. Each `/p` contains
`[degree, pairIndex, noteIndex]`. Pair order is AB, AC, BA, BC, CA, CB, AA, BB,
CC. A=[2,4,8], B=[6,5,4], C=[10,9,8] in Ab Lydian.

`parts/bloom-form.scd` selects and reuses those trace phrases for recognizable
reprises, rests, support and relays; it records `sourceFrame` for each pitched
foreground event. Form/orchestration are written SC decisions. The trace is
not a claim that every raw frame is played unchanged or that the new full song
has been driven by a live desktop Orca transport.

## Sources and sound

The accepted `lbCorridorGlass` core is reused from the saved KOL-43 sketch:
real Eneasz glass resonance becomes a recorded vocal body through native
FluCoMa 1.0.10 audio transport. The initial attack and pitched dry anchor stay.
The choir/floor use the existing credited Hoshino Hanami UW/AA cycles.

New support uses the CC0 Karoryfer String Cyborgs Ironface bowed-body loop,
measured at C3 (130.80823 Hz), plus sparse soft water punctuation derived from
an existing CC0 Nox_Sound preview. No additional plugin is needed.

Credits, source limitations and preparation settings are in
`samples/corridor-glass/credits.json`, `samples/warm-corridor/credits.json`,
and `samples/ecology-v1/credits.json`. The water recording is a prepared
compressed-preview derivative. Required files have explicit Git exceptions;
licensed Tanzbar sources remain outside redistribution.

## Render

Use the project launcher and filtered runtime from the repository root:

```sh
preview_dir=$(mktemp -d)
LB_SCORE_OSC="$preview_dir/bloom.osc" QT_QPA_PLATFORM=offscreen \
  ./bin/sclang -D "$PWD/tracks/lattice-bloom/score.scd" \
  > "$preview_dir/language.log" 2>&1
nix --extra-experimental-features 'nix-command flakes' develop --impure \
  --file nix/runtime.nix --argstr projectRoot "$PWD" devShell -c \
  scsynth -N "$preview_dir/bloom.osc" _ \
  "$PWD/tracks/lattice-bloom/renders/my-lattice-bloom.wav" \
  48000 WAV float -i 0 -o 2 -D 0 -m 262144 -w 2048 \
  > "$preview_dir/render.log" 2>&1
```

`LB_START_BAR=57 LB_BAR_COUNT=8` selects an independent passage reconstruction.
Sustaining harmony is restored at its envelope position, and selected notes'
reflections continue across the excerpt boundary. Its room starts empty;
for exact in-context excerpts, crop the verified full mix with a lead-in.

`parts/render-bloom.py` also freezes music/samples and filtered runtime recipes,
retains the actual launcher/score/logs/commands and checks stereo 48 kHz floating
WAV duration, finite non-silent samples, headroom and release. It requires
NumPy and SoundFile; an optional `--ffmpeg` executable writes an MP3.
Each `--name` gets a distinct evidence directory and never overwrites a take.

`docs/full-bloom.json` records the delivered source hashes, actual checks,
review scope and listening state. Private live lifecycle evidence is described
in `docs/bloom-lifecycle.md`. No full-song live/desktop-Orca/Emacs test is
inferred from an offline render or the scoped short lifecycle tests.

KOL-45 tracks this full-song pass. Album placement remains open. Older source
experiments and audio remain available as historical alternatives.
