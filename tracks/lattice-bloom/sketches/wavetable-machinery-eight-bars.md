# Wavetable instrumentation audition — KOL-26

The darker arrangement helped only a bit. The user's latest feedback is that
the FM lead's operator structure and the bass's bubbliness still sound generic.
They requested reworked instrumentation, effects, and a wavetable engine.

This listening alternative asks whether a grainier wavetable lead and a
steady, clipped bass give the fixed hook a more distinctive, physical identity.
It uses the same eight source bars, 9–16 at 116 BPM, as KOL-24. Sound choices
below are the assistant's proposed experiment; musical acceptance is pending.

## Voices and effects

`wavetable-machinery-engine.scd` loads the preceding arrangement sketch and
replaces the FM and round-bass definitions with separately named voices.
SuperCollider's native VOsc engine interpolates between adjacent tables:
eight handcrafted lead spectra and four bass spectra, each in a 2048-frame
mono buffer. Tables are synthesized from the documented harmonic arrays;
there are no new samples, plugins or external presets.

The lead uses one oscillator with an asymmetric harmonic spectrum, a short
table scan within each note, a parallel folded edge and a fixed notch. Its
hold is 0.78 times the preceding version, with a 3ms attack and 120ms release.
Orca's existing algorithm table now selects wavetable scenes; the old index
table controls folding. This preserves meaningful native Orca macro movement
while removing the six-operator FM configuration from the rendered voice.

The bass holds a stable pitch without glide or filter pluck. A 9ms attack,
flat gate and 48ms release replace the previous rounded decay. Saturated
wavetable upper harmonics sit above a sine sub. The existing bass notes,
kick accents and two-bar breathing space remain.

Phrase-tail sends feed short stereo echoes at 3/4 and 5/4 of a beat, with a
small +37/-53Hz frequency-shifted, allpass return. Return filtering keeps the
low end dry. The longest hook note gets the strongest send; most attacks get
only a small send. The existing quiet room and sparse chord touches remain.

The hook's pitches, onsets and velocities are identical to KOL-24. All
percussion and chord OSC messages, including timestamps and controls, were
compared with the actual preceding score and are identical. The passage has
32 lead notes, 24 kick attacks, 24 bass attacks and four chord notes.

## Listening

All files are 48kHz stereo float WAV, 22.772 seconds including release:

- Mix: `../renders/lattice-bloom-wavetable-machinery-bars09-16-matched.wav`
- Exposed lead/bass with effects:
  `../renders/lattice-bloom-wavetable-machinery-bars09-16-solo-matched.wav`
- Same new mix with the new echo return muted:
  `../renders/lattice-bloom-wavetable-machinery-bars09-16-dry-matched.wav`
- Previous instrument reference:
  `../renders/lattice-bloom-dark-physical-bars09-16-matched.wav`

Music starts at 0.1 seconds. The first strong echo reply enters around 3.3
seconds; the wavetable scene changes at about 8.4 seconds. Both new mixes
match the previous preview's active-passage RMS. The exposed voices use the
same gain as the wet mix, preserving their relative mix level. Wet-mix gain
is -0.917dB; peak is -9.15dBFS. Matching by RMS is a level comparison, not a
claim that different spectra have identical perceived loudness.

## Reproduce

Run the real pinned Orca core for 256 frames using
`tools/orca-session/compile.mjs` and `dark-physical-eight-bars.orca`. The
resulting TSV is byte-identical to KOL-24's saved trace. The standalone
offline entry point owns its table buffers and supports three render modes:

```sh
LB_TRACE=/absolute/path/to/trace.tsv \
LB_SCORE_OSC=/absolute/path/to/wavetable.osc \
LB_WT_MODE=mix QT_QPA_PLATFORM=offscreen \
  ./bin/sclang -D \
  "$PWD/tracks/lattice-bloom/sketches/wavetable-machinery-eight-bars.scd"
```

Render the score through the pinned project's `scsynth -N` with 48kHz,
WAV float, `-i 0 -o 2 -D 0`. Use `LB_WT_MODE=dry` to mute the new echo
return or `solo` for lead/bass without percussion and chords. The older
quiet room remains in every mode. Apply the documented gain if comparing
the unadjusted renders with the delivered files.

All three scores compiled and rendered successfully. Language/server logs
were inspected; output checks covered duration, channel count, finite and
non-silent samples, headroom and a clean ending. Exported OSC was inspected
for correct wavetable allocations/fills/releases, new voice names and event
counts. The final half-second peaks are below 1e-8. These checks establish
technical behavior; the user's listening response establishes musical fit.

Source hashes, score/log/audio hashes, exact gain settings, event counts and
temporary evidence paths are in `../docs/wavetable-machinery-eight-bars.json`;
the compiled trace is beside it. Base revision is `f6e52e3`; this experiment
is uncommitted. The main score, live receiver, Nix dependencies and Emacs
launcher are unchanged. This is an offline sketch, with no new live or
full-song validation claimed.

Engine reference: [SuperCollider VOsc documentation](https://docs.supercollider.online/Classes/VOsc.html).
