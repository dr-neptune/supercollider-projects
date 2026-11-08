# Orca answers the lead, then anticipates it — KOL-41

The user approved an eight-bar listening experiment after finding the
continuous-kick version too trance-like. Keep the accepted chords and
expansive room, but make the drums participate in a responsive exchange
that becomes predictive. Album placement remains a listening decision.

## Listen

- `../renders/lattice-bloom-orca-answer-anticipate-96bpm-eight-bars.wav`
- `../renders/lattice-bloom-orca-answer-anticipate-96bpm-drums-only.wav`

Both are 29.345-second stereo 48 kHz float WAVs: 100 ms lead-in, eight bars
at 96 BPM, one resolving downbeat and 8.62 seconds of release. The full mix
matches KOL-37's active eight-bar RMS; the drum isolation shares that gain.
Mix peak -8.16 dBFS, drums -10.87 dBFS, final half-second below 0.000001.

| Preview passage | Relationship |
| --- | --- |
| Bars 1–2, starting 0.1 s | Drum gestures follow their lead gestures by one beat (625 ms). First reply at 0.725 s. |
| Bars 3–4, starting 5.1 s | The replies shorten their wait to half a beat (312.5 ms). |
| Bars 5–6, starting 10.1 s | Drums use phrase memory to arrive one sixteenth early (156.25 ms). First early tom/rim at 11.194 s precedes the F5 chord at 11.35 s. |
| Bars 7–8, starting 15.1 s | The same gestures arrive two sixteenths early (312.5 ms). |
| 19.788 → 20.1 s | The final kick precedes the resolving D-minor chord. |

At the transition into anticipation the first gesture's possible early
position has already passed. A gap is left before the early tom/rim
enters. This is a boundary choice in the cyclic native patch, recorded
explicitly rather than filled with another independent drum hit.

Listening question: can the listener hear a responsive exchange become
anticipatory while recognising the same musical partners?

## What Orca actually does

`answer-anticipate-eight-bars.orca` preserves the existing lead/bass grid
and adds a native phrase-memory panel. `make-answer-orca.py` lays out the
editable grid; it does not calculate any musical events.

The existing lead gate is shared through `V/K`. A structural-role table
selects phases 0, 8, 16 and 22, corresponding to D5/F5/A4/C5 in the fixed
soprano. `M` admits a role only when the actual lead gate fires. `P` writes
those events, including intervening zeros, into a persistent 32-cell ring.
`Q/G` project that memory into a `T` reader. Four native `I` phase counters,
selected by `C/T`, read at late4, late2, early1 and early2 positions.
The early reads encounter previous-phrase memory; there is no prewritten
drum onset table and no random operator.

Native `/r` packets contain role, state, remembered index and present
phase. SuperCollider maps these packets to sample syllables. It does not
compute reply delays or anticipation offsets. Roles remain recognisable:

- 3: centered kick.
- 6: low tom plus light rim.
- 9: quieter kick plus rim.
- 12: low snare plus clap, with the retained 20.3125 ms clap flam.

There are sixteen reply gestures and 28 sample triggers. No continuous
quarter-note kick or independent hat pattern is added. Exact per-hit
levels and sample settings are in `answer-anticipate-drum-plan.scd`.

All chord/bass MIDI notes, onsets, velocities and gates match the previous
accepted chord control, including the return. The original native melodic
and bass trace packets also match. Same Flawed Science Poly/Dark Bass
presets and host gains; the KOL-37 stereo JPverb/early-reflection,
distortion, filtering, width and ducking algorithm is unchanged. No new
sample or plugin. Common-tone legato was discussed but is not part of this
pass, to keep the rhythmic relationship as the audible question.

## Reproduce

Use the pinned Orca app from the filtered Nix runtime and a project Node
interpreter. Execute 256 frames from a fresh grid; the first 128 frames
fill the memory and the last 128 supply the listening passage.

```bash
python3 tracks/lattice-bloom/sketches/make-answer-orca.py
node tools/orca-session/compile.mjs "$orca_app" \
  tracks/lattice-bloom/sketches/answer-anticipate-eight-bars.orca 256 \
  "$work/native.json" 96
cp "$work/native.tsv" \
  tracks/lattice-bloom/docs/answer-anticipate-eight-bars-trace.tsv
python3 tracks/lattice-bloom/sketches/open-room-capture.py \
  "$capture_directory" mix \
  tracks/lattice-bloom/sketches/answer-anticipate-drums.scd
```

Choose fresh absolute work/capture directories. The wrapper overrides the
capture helper's initial `LB_TRACE` with this sketch's compiled trace.
`check-answer-orca.mjs` accepts Orca app, patch and result JSON paths and
executes the actual pinned operators in independent VMs.

## Evidence and limits

Native checks verify deterministic traces and actual causality:

- Removing a lead gesture removes its delayed reply immediately.
- Removing it as anticipation begins preserves the first early reply from
  previous-phrase memory, then removes that reply on the next cycle.
- Halting the memory writer silences all replies while preserving every
  melodic packet.

The bounded actual Surge take was recorded through `bin/sclang` after both
programs were ready, with owned server ports, private PipeWire runtime and
separate VST/XDG state. Verified all reply-to-lead offsets, packet-to-audio
event mapping, exact chord/bass control equality, initial recorded drum
silence and first answer, eight 96 BPM audio markers (maximum 16 ms offset,
within one 1024-frame driver period), common level matching, finite stereo
48 kHz float output, duration, headroom and full endings. Drum stem trim
accounts for the master's 20 ms limiter delay.

Current source snapshots, native trace/core hashes, actual commands,
recordings and export script: `../renders/.kol41-answer-anticipate/`.
Metadata, offsets, events, audio hashes and actual lifecycle results:
`../docs/answer-anticipate-eight-bars.json`.

This is a compiled native Orca performance rendered with the established
VST capture path. No new live desktop Orca/Emacs interaction result or
full-song integration is claimed. Prior takes and the main live receiver
remain available; work is uncommitted and musical fit awaits feedback.
