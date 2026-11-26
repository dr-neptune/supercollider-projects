# Recorded-source interlude quality audition

User rejects V10's source and effect quality while retaining the idea. Clarifying
answer: **Both**, source sounds and grainy/warbly processing. Decision
a405503366de4360a3b48b8c146ef983, source
`chat:2026-11-14-v10-idea-there-both-sources-and-processing-low-quality`.

One question: does a recognizable recorded instrument with restrained processing
give the miniature enough body/clarity to work? Rebuild only pocket fairground,
same bars31–32 and eight-bar29–36 context. Accepted V9 score/master/checkpoint,
all main parts, other scenes and total form remain unchanged. Separate audition,
not integration. Prior native synthetic/granular/resonator miniature stays as
the matched comparison. No inference of musical acceptance from metadata.

Diagnosis from source/code: previous B used exposed Ringz resonators, mono
TGrains derived from the plain fugue tone, latch clicks and FreeVerb. These
are plausible contributors to the reported artificial/grainy character; this
is an inference, not an independent listening judgment or a bitrate defect.

Reuse recorded VSCO2CE harp already prepared for Lattice Bloom, pinned upstream
440300901dfe9275fd84e0b7763af1f8443ae62e, existing nix/lattice-bloom-harp.nix.
Four unmodified stereo PCM16/44.1k recordings E5/G5/B5/D6 plus exact license,
measured-root map and credits copied to this track. No new engine/library
version/runtime change, no concurrent Lattice files edited. CC0 redistribution
explicitly allowed; track-local Git exception permits these required sources.
Sample quality must still be judged in the target song.

Play the accepted four-bar subject in two bars, octave up: F#5/C#6/B5/A5/C#6/
E5/F#5, durations scaled0.5. This keeps transposition within about2semitones
of the nearest recorded root, using measuredHz tuning. Maintain original stereo
(G5 is partially anticorrelated), original sample levels, natural attacks and
complete3.9–6.6s decays. Gentle70Hz highpass/8.5kHz lowpass; no granular engine,
pitch modulator, resonator or aggressive drive in this candidate.

Two related conditions: natural recorded phrase; same phrase with a quiet
reverse-string breath into the landing (−20dB RMS relative to direct) and short
0.75s/12ms room (−18dB relative). New combined scene matched to old scene RMS,
then each complete context matched to the delivered V10 passage. These are
assistant arrangement/processing choices, not explicit user source approval.

Render15.545s context (same8bars+1s release) and a complete solo. Same20ms entry/
150ms bed exit on comparisons; new natural tails kept. Preserve old ducked-bed
audio and source timing, scene3.636s/landing7.273s. Freeze inputs/runtime, verify
seven actual notes/source rates/stereo/attacks/tails, native allocation/free,
unchanged old reference/bed and V9 source/master hashes, target ratios/matching,
finite48k stereo, duration/headroom/ending and output hashes. Main context,
natural-vs-treated and old-vs-new comparisons plus dry/room/reverse stems.

First yxmxba0a native pass compiled/rendered correctly; the source-identity
assertion compared the pre-write float64 edit curve to stored float32 samples.
Actual rendered reference/bed are sample-identical to their stored sources
(zero error). Reload stored inputs before testing identity; retain the first
raw/source/logs and rerun a complete source-bound pass with this correction.
