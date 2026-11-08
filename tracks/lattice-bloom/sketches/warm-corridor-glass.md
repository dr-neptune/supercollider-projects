# Warm corridor — glass opening into a vocal body (KOL-43)

The user responded positively to the warm infinite-corridor preview, then
asked for more beautiful sound design and a foreground more interesting
than the usual soft piano. This pass changes that source and keeps the
accepted musical passage as the control.

## Listen

`../renders/lattice-bloom-warm-corridor-glass-breath-eight-bars.wav`

Same **44.217-second** passage: eight bars at 72 BPM, lead-in and full
release. The new voice appears around **1.2 s**. Complete-mix active RMS
matches the user-heard KOL-42 preview (0.052); peak is **-11.78 dBFS**.
The source-only file `lattice-bloom-warm-corridor-glass-breath-foreground.wav`
and dry diagnostic file beside it use the same gain.

Listening question: does the evolving foreground retain warmth while
making the melody more distinctive?

## Source design

A real recorded spoon-on-glass resonance is tuned to each written note.
The initial impact remains tangible; its ringing body gradually takes on
the spectral shape of the existing UW/AA vocal cycles. The source is a
new proposed timbre, not yet a user-accepted sound.

The already-pinned FluCoMa 1.0.10
[AudioTransport](https://learn.flucoma.org/reference/audiotransport/)
interpolates between the two spectra. Settings: window/hop/FFT/maxFFT
1024/64/2048/2048, interpolation 0.05→0.12→0.60→0.74. First 25 ms of
delayed dry glass preserved; 80 ms body introduction, 30% dry pitched
anchor. Target uses 91% UW / 9% AA, 160 ms attack and a warm filtered
release. A quiet 7.1/13.7 ms allpass halo gives the source a small stereo
body. Exact values are in `warm-corridor-glass-voices.scd`.

The piano sample and SynthDef are absent from the compiled candidate.
All 49 musical event records match KOL-42: notes/onsets, harmonic voice
changes, fixed floor and upward reflections. The original floor/pad/space
SynthDefs are loaded unchanged; only the foreground definition is replaced.
Its envelope/body changes are part of the new source design.

## Evidence

Actual native FluCoMa processing compiled and rendered through the same
offline corridor contract. Source nodes are scheduled 1024 samples early;
the dry anchor is delayed equally. The measured first dry onset is
1.18308 s versus intended 1.18333 s, within one 64-sample NRT block.

Independent source-only renders of old and new foregrounds isolate the
unchanged backing. Subtracting those dry source renders from their full
dry counterparts leaves a backing difference below **1.5e-8 peak**.
Unadjusted foreground RMS differs by only **0.062 dB**. No separate
foreground gain compensation was needed. Whole-mix candidate gain is
1.794561, compared with the reference's 1.791176.

All three delivered/diagnostic files are finite, non-silent, stereo 48 kHz
float WAV with headroom and a zero final half-second. Source/sample,
OSC/raw/audio/log hashes, exact settings, event equality and measured
checks: `../docs/warm-corridor-glass.json`. Frozen source, actual commands
through logs, source-only fixtures, raw takes and export script:
`../renders/.kol43-corridor-glass/`.

Source glass is the existing CC0 HQ-preview derivative by Eneasz,
Freesound 206066, from Things That Answer. Its copied WAV and source crop,
pitch measurement, quality and license record are in
`../samples/corridor-glass/credits.json`. Existing Hoshino Hanami / Lotte V
cycle credits and generation history remain in `../samples/warm-corridor/`.
No new download, voice inference, engine install or packaging change.

The shared studio tool has no adapter for the corridor contract; its
Lattice Bloom adapter reproduces the historical Surge/Tanzbar room control.
The existing named offline harness was therefore used, with its exact
scope retained. No shared integration/runtime tier, live Orca, Emacs or
live emergency-stop/reload result is claimed. No browser player started.

Work is uncommitted. Original accepted mood reference, main score, earlier
alternatives and concurrent project work remain preserved.
