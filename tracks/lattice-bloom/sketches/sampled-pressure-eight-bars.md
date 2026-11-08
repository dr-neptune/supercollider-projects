# Sampled drums and chord texture — KOL-27

The user says the wavetable version sort of works but needs another push,
and suggests textural chords or more intensive sample-based drums. This
eight-bar listening pass keeps the KOL-26 hook, voices and effects intact
and compares two proposed ways to increase its density and impact.

The musical question is whether sampled drums provide the missing push,
and whether short chord textures add useful tension behind that groove.
These are assistant choices for listening, pending the user's response.

## Variants

- **Drums:** chopped backbeats, hats, ghosts and brief rolls from two existing
  project break samples. The original synthesized low kick remains, with a
  highpassed sample layer adding skin above it. The previous sparse chord
  touches remain as quiet harmonic punctuation.
- **Drums plus texture:** the same sampled drum messages, plus eight short
  grainy chord gestures between hook attacks. There is no new sustained pad.

The lead, bass and lead-effect SynthDefs are byte-identical to KOL-26. Their
notes and controls are unchanged. Tempo stays 116 BPM and the melody repeats
four times across source bars 9–16. Each mix contains 32 lead notes, 24 bass
attacks and the original 24 synthesized kick anchors.

## Drums

The two CC0 break sources by deadrobotmusic are reused from Open Windows,
with byte-identical copies in `../samples/breaks/`. Credits, source URLs,
quality, previous processing and hashes are beside the samples. These are
prepared derivatives of high-quality MP3 previews, not lossless originals.
No new audio download or dependency was needed.

The sketch selects individual attacks and room fragments rather than playing
a complete break loop. Snare rates vary from 0.88 to 0.96; hats use a small
rate/pan pattern; ghosts use shorter envelopes and higher filtering. A small
parallel saturation branch roughens the drum channel. Brief 32nd/48th-note
replies, including a reversed fragment, enter at sixteenth phases 27 and 31
of each two-bar cell. Their timing comes from actual native Orca clock ticks.
The existing algorithm macro also selects the sample bank.

There are **142 sample slice nodes** in each variant. Their source bounds and
parameters were inspected in the exported scores, and every sample message
is identical between the two variants after excluding node IDs. Existing
snare/hat/ghost SynthDef nodes are replaced; the original low kick is kept.

## Texture

Four-note upper voicings come from the existing harmonic palette:
`[62,65,69,76]`, `[59,64,65,69]`, `[63,67,70,81]`, `[61,67,70,76]`.
Two gestures per two bars enter at sixteenth phases 2 and 24. The first has
a 240ms hold and gain 0.16; the shorter answer has a 120ms hold and gain 0.11.
Each swells for 150ms and releases in 170ms. Wavetable scan, sample-and-hold
texture, slight independent detuning and a short allpass shell give the chord
a rubbed, grainy surface. Filtering at 430Hz/3900Hz leaves the sub and bright
drum attacks exposed.

An initial quieter texture was checked in isolation: its peak was 0.03196
before mix gain. It was brought forward by roughly 9.5–9.8dB for the delivered
comparison. That diagnostic belongs to the earlier quiet source snapshot,
preserved under `quiet-chord-level/` in the temporary evidence directory.

## Listening files

- `../renders/lattice-bloom-sampled-pressure-bars09-16-drums-matched.wav`
- `../renders/lattice-bloom-sampled-pressure-bars09-16-both-matched.wav`
- Reference: `../renders/lattice-bloom-wavetable-machinery-bars09-16-matched.wav`

All three are the same 22.772-second passage including release. Music starts
at 0.1 seconds; the chord texture enters at 0.36 seconds in the second mix.
The first extra drum roll starts at about 3.6 seconds. Playback gain matches
the preceding wavetable preview's active-passage RMS: approximately -1.236dB
for drums, -1.255dB for drums plus texture. Matched peaks are -6.53/-6.55dBFS.
RMS matching supports comparison; perceived loudness can still differ with
the new spectra and transients.

## Reproduce and verification

Compile `dark-physical-eight-bars.orca` using the pinned core through
`tools/orca-session/compile.mjs`, running 256 frames to preserve startup
history. The resulting trace matches KOL-26 byte for byte. Then export:

```sh
LB_TRACE=/absolute/path/to/trace.tsv \
LB_SCORE_OSC=/absolute/path/to/pressure.osc \
LB_PRESSURE_MODE=both QT_QPA_PLATFORM=offscreen \
  ./bin/sclang -D \
  "$PWD/tracks/lattice-bloom/sketches/sampled-pressure-eight-bars.scd"
```

Choose `LB_PRESSURE_MODE=drums` for the first variant. Render with the pinned
`scsynth -N`, at 48kHz WAV float with `-i 0 -o 2 -D 0`. The offline score owns
and releases its wavetable and sample buffers; it does not install a live
receiver. Replay gains and full event controls are in the metadata JSON.

Both final compiles/renders passed and their logs were inspected. Verified
sample loads/bounds, correct four-note chord control arrays, expected event
counts, preserved voices and musical controls, stereo 48kHz float format,
duration, finite/non-silent audio, headroom and clean tails. The initial chord
render failed because a nested frequency array in a raw OSC message was
encoded as a blob; `asOSCArgArray`, matching `Synth.new`, fixes the handoff.
Final scores and audio were regenerated after that fix and the level change.

Hashes, exact controls, event counts, gains and evidence paths are recorded in
`../docs/sampled-pressure-eight-bars.json`, with the trace beside it. This is
uncommitted work based on `f6e52e3`, preserved as separate listening sketches.
The main song, live receiver, Nix packaging and Emacs launcher are unchanged.
No new full-song or live-lifecycle result, or musical acceptance, is claimed.
