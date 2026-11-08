# Darker eight-bar groove audition — KOL-24

The user approved the darker, more physical direction and requested a fixed
hook, stronger kick and bass, and less chord wash. This is a listening
alternative for source bars 9–16, not an integration into the main song.

The question is whether the same melodic cell now feels like a foreground
statement over a weightier, more deliberate groove. The musical choices below
are an assistant first pass; acceptance awaits the user's listening response.

## Changes

- Repeat D5–A4–C5–F5–E5–D5–A4–C5 four times, with its original attack rhythm.
  Disable the native ring writer in a separate Orca program. The existing
  counters, readers, FM algorithm/index changes and velocity pattern remain.
- Replace the kick and bass's independent pulse cycles with a shared two-bar
  rhythm at sixteenth positions `0,6,10,16,23,28`. The bass plays root, fifth,
  root, root, octave and fifth against the existing harmonic roots. Native
  `C/T/F/V/K` operators generate the composed patterns.
- Give the shared downbeats extra kick weight; raise bass gain and tighten its
  decay from 0.76 seconds to 0.34 on anchors and 0.26 on other notes. The existing
  kick and bass attacks are preserved. The end of each two-bar cycle breathes.
- Keep two quiet, two-note chord touches at source bars 9 and 13: four chord
  notes in the passage, versus twenty in the reference. Lower their gain and
  hold time. Reduce the FM channel send and room level, and omit the old zap
  flurries for this focused backbone test.

All SynthDefs are reused. In particular, the actual exported six-operator FM
SynthDef is byte-for-byte identical in both renders. Tempo remains 116 BPM.

## Listening files

All paths below are relative to the repository root:

- New, level-matched mix:
  `tracks/lattice-bloom/renders/lattice-bloom-dark-physical-bars09-16-matched.wav`
- Current reference, freshly rendered over the same passage:
  `tracks/lattice-bloom/renders/lattice-bloom-dark-test-reference-bars09-16.wav`
- New unadjusted mix:
  `tracks/lattice-bloom/renders/lattice-bloom-dark-physical-bars09-16.wav`

The music enters at 0.1 seconds. Listen to the shared kick/bass accents and the
space at the end of each two-bar cycle. Each file lasts 22.772 seconds: eight
bars plus lead-in and the complete effect release. New mix gain is +0.383 dB
to match the reference's active-passage RMS. Matched peak is -5.85 dBFS.

## Reproduce

Compile `dark-physical-eight-bars.orca` with the existing
`tools/orca-session/compile.mjs`, executing 256 frames so the selected passage
retains its native startup history. Export through `tracks/lattice-bloom/score.scd`
using these environment variables:

```sh
LB_ENGINE_PATH="$PWD/tracks/lattice-bloom/sketches/dark-physical-eight-bars.scd" \
LB_TRACE=/absolute/path/to/dark-trace.tsv \
LB_SCORE_OSC=/absolute/path/to/dark-score.osc \
LB_START_BAR=9 LB_BAR_COUNT=8 QT_QPA_PLATFORM=offscreen \
  ./bin/sclang -D "$PWD/tracks/lattice-bloom/score.scd"
```

Render that OSC score with the pinned project's `scsynth -N`, at 48 kHz,
stereo, WAV float. Render the reference with the main Orca program and omit
`LB_ENGINE_PATH`. See the track README for the general compilation recipe.

The source hashes, trace, exact settings, event counts, audio measurements and
log locations are recorded in `../docs/dark-physical-eight-bars.json`. Both
language and server logs were inspected. These are offline renders; historical
full-song and live-lifecycle results remain attributed to the earlier source.
