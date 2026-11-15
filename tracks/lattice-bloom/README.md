# Lattice Bloom

The complete rework runs **4:18**, including the room’s release. Its 72 bars at
72 BPM grow from three glass notes, C, E-flat and B-flat. Bowed strings take up
their rhythm. At the bloom, the same pitches are the highest strings of three
rolled harp chords. The floor stays at A-flat 2 until the last two bars.

**Final master, approved November 14, 2026.** [Listen to the MP3](renders/lattice-bloom-final.mp3)
or [download the 48 kHz stereo WAV](renders/lattice-bloom-final.wav).
These files are byte-identical to the approved `lattice-bloom-full-rework-v1` take.
The earlier ecology arrangement and its gentler bowed version are available in the 104-bar edition.
The native FluCoMa build used here requires x86-64 Linux.

| Time | Bars | What happens |
| --- | --- | --- |
| 0:00 | 1–8 | Glass states the theme. Single pitches move inside the held choir. |
| 0:27 | 9–16 | A bowed string answers an octave below, with the same spaces between the notes. |
| 0:54 | 17–24 | The call branches in two directions and moves at two speeds. |
| 1:20 | 25–32 | Two short rolls introduce the sound of the harp. |
| 1:47 | 33–40 | The harmony takes on a D-flat colour, then thins to one upper note over the floor. |
| 2:14 | 41–48 | Fragments of the call gather and leave a rest. |
| 2:40 | 49–64 | Three swept chords sing the opening. A single afterimage hangs over the third chord. A higher answer begins around 3:08. |
| 3:34 | 65–72 | Glass returns. Its last three attacks grow further apart. Only the ninth and the room outlast the floor. |

## Play

Open `score.scd` in Emacs with the project helper loaded and use **C-c r**.
**C-c C-s** stops playback. The native player loads the credited samples,
uses owned audio buses and groups, and supports stop/reload during loading.
It needs at least 65536 KB audio memory and 1024 wire buffers; it sets these
before boot and reports a running server that needs restarting.

The rework loads by default. Set `~lbBloomEdition=\ecology` before evaluating
the score to play the earlier edition, or `~lbBloomEdition=nil` to restore the
default. The equivalent environment setting is `LB_EDITION=ecology`.

The rework’s private live checks covered the arrival, the last bar, edition
changes and cleanup. The complete listening file comes from the offline score.
In the older 104-bar edition a dense live passage exceeded this machine’s
real-time budget. Its measurements are in `docs/gentle-full-lifecycle.md`.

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

A second native grid, `sketches/bowed-pad-growth.orca`, passes a fixed control
budget of 35 among the five current chord tones every seven beats. Its actual
output is retained in `docs/bowed-pad-growth-trace.json` and `.tsv`. Six-second
smoothing and the accepted calm engine make those changes gentle. The added
body favours the warmer middle tones; original upper colour stays in the choir.
This budget describes control values, not constant acoustic power.

`parts/bloom-form.scd` reads the native trace and retains the original
104-bar ecology plan. `parts/rework-form.scd` sets the 72-bar rework’s
harmonies, rests, roles and register changes. It retains the native source
frame of each pitched foreground gesture. `parts/bloom-score.scd` schedules
either arrangement for offline rendering or the private live player.

## Sources and sound

The accepted `lbCorridorGlass` core is reused from the saved KOL-43 sketch:
real Eneasz glass resonance becomes a recorded vocal body through native
FluCoMa 1.0.10 audio transport. The initial attack and pitched dry anchor stay.
The choir/floor use the existing credited Hoshino Hanami UW/AA cycles.
The calm pad engine lives in `parts/calm-bowed-pad.scd`. Each arrangement sets
the entrances and intensity of its bowed body through `parts/gentle-bloom.scd`.
The 72-bar score brings in the six stereo VSCO 2 Community Edition harp samples
(CC0). A select upper string keeps its own recorded attack for 120 ms, opens
into the pitched UW/AA and Ironface sustain, then releases independently.
Three granular voices read the same recorded strings once at the first crest.
Their nearest-pitch map, upstream credits and redistribution terms are in
`samples/harp-v1/`. The bowed, vocal, room and glass engines use the existing
pinned runtime.

Set `~lbBloomBowedEnabled=false` before loading the score for a comparison
without the added layer. That request is captured when the form loads; changing
it later does not alter a running take. Earlier bowed audition wrappers use
this opt-out so their own layers are not doubled.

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

To recreate the final WAV and MP3 in a fresh checkout, run the following from the repository root.

```sh
python3 tracks/lattice-bloom/parts/render-bloom.py --edition rework --diagnostics --name lattice-bloom-final
```

Use `--start-bar` and `--bars` for an excerpt. `--diagnostics` also retains dry
and room stereo pairs beside the mix. `--edition ecology` renders the earlier
104-bar form. Use a new name when a render of that name already exists. `--match-to` accepts a complete
WAV of the same edition for an equal-level comparison. The full rework uses a
constant 2 dB mix lift from its first balance pass. Measurements and the
comparison with the album’s *Things That Answer* are in `docs/full-rework.json`.

`docs/full-bloom.json` records the delivered source hashes, actual checks,
review scope and listening state. Private live lifecycle evidence is described
in `docs/bloom-lifecycle.md`. No full-song live/desktop-Orca/Emacs test is
inferred from an offline render or the scoped short lifecycle tests.

KOL-45 retains the accepted original full song. KOL-46 records the gentler
texture acceptance and the earlier added-tension feedback. KOL-47 tracks the subsequent full rework and the earlier
gentle-pad integration; `docs/full-gentle-bloom.json` holds its exact evidence.
The new bowed-form and scoped lifecycle checks are described in
`docs/gentle-full-lifecycle.md`. Album placement remains open. Older source
experiments and audio remain available as historical alternatives.

## Earlier harp listening passes

Three November 14 studies used the longer ecology edition. Individual plucks
proved less appealing to the user than glides and rolled chords. Seven broad
gestures across bars 77–84 then established the preferred articulation. The
subsequent preview kept those attacks and extended their decays into a bowed
vowel, with grains over the bloom. The user found the effect possibly too
subtle and asked to reconsider the song’s momentum.

The matching mixes, stems and settings for each study are indexed in
`docs/harp-build-audition.json`, `docs/harp-glides-audition.json` and
`docs/harp-breath-audition.json`. All three remain reproducible against their
original edition.
