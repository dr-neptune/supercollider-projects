# Musical hinge first listening draft

The user requested the sixteen-bar hinge and emphasized “Let's not forget to
make this musical!” This pass adds a repeatable footstep/key/paper groove,
sampled-glass bass and held chord voicings around the accepted Solresol voice.
The early answer, stopped walk, reduced scale and reveal sit within that passage.

## Listen

`renders/things-that-answer-hinge-sixteen-bars-v1.wav` is **37.454 seconds**:
16 bars at 116 BPM, 0.35-second lead-in and four-second release.

| Entry | Event |
| --- | --- |
| 0.35 s | Glass call and walking groove; the recorded street phrase is already underneath |
| 4.49 s | First reply, establishing its expected place |
| 12.38 s | Second reply arrives 0.75 beat (0.388 s) early |
| 12.76 s | The next expected footstep is absent; the phrase continues |
| 16.90–18.97 s | One bar of space, then quiet close objects and a small glass fragment |
| 25.18 s | The same recorded street phrase is exposed; the direct lead is absent |
| 29.32 s | Second street statement, with a gentle harmonic bloom |

`renders/things-that-answer-hinge-street-phrase-exposed-v1.wav` is a 5.5-second
diagnostic of that recorded cell, played at the mix's sample/master gain.
`renders/things-that-answer-hinge-street-bed-full-v1.wav` preserves the full
same-level bed-only control, including the gap.

The focused listening question is whether the street reveal feels like a
musical arrival after the early answer and gap. Its success needs the user's
listening response; identical source playback establishes the evidence for the
reveal, not the listener's experience of it.

## Musical choices

The chord movement is **Cmaj9 -> Am9 -> Fmaj7(#11) -> Am9**, followed by a sparse
low A and **Fmaj7(#11) -> Cmaj9/E** at the return. Bass and harmony use the
existing glass recording at lower playback rates with soft envelopes. No new
instrument library or external recording was introduced.

The walking pulse uses alternating late steps by 0.055 beat (about 28 ms), varied
source cuts and levels. Keys and paper supply offbeats. The call is **Dore milasi
domi**; the proposed reply **Domi milasi dore** keeps the same internal syllable
spacing while exchanging the pronoun contours. It means *You love me*, an
affirmative statement. The first call starts at beat0, reply8, second call16,
early reply23.25. Footsteps are scheduled only before beat24.

The first render's harmony could compete with the exposed street line. That
alternative remains at `renders/things-that-answer-hinge-harmony-forward-v0.wav`.
The delivered version reduces the harmonic bus to 0.38 at beat48, then 0.62 at
beat56. The recorded cell stays at **0.45 gain throughout**. These are the
assistant's orchestration choices for this first musical draft.

## How the reveal is constructed

One immutable stereo file, `samples/hinge-v1/street-cell.wav`, plays at beats
**0, 8, 16, 24, 48, 56**, always from frame0 at its original rate, level and pan.
The pitched bodies, physical impacts and timing were rendered together before
arranging the passage. No new lead is added at beat48. The last four bars change
the surrounding foreground and harmonic balance so that existing material has
room to be heard.

The cell uses the previously credited glass, keys, latch, paper and bus sources.
The walking pulse uses the separate sidewalk recording. All source recordings
and accepted earlier previews retain their original hashes.

`sketches/hinge-street-cell.scd` is the export-only preparation score. It uses the
accepted FluCoMa transport voice, a 0.35-second lead, 32-frame server blocks and
an exact 16800-frame trim. All seven body anchors measured within 1.72 cents of
their intended pitches in the cell's analysis windows. Detailed preparation,
source and derivative hashes are in `hinge-street-cell-v1.json`.

## Playback and verification

Open the saved `sketches/hinge-sixteen-bars.scd` in Emacs and use `C-c r` with the
existing project helper. `C-c C-s` stops it. Offline export uses
`TTA_HINGE_SCORE_OSC`; `TTA_HINGE_VARIANT=bed` selects the bed-only control.
Use the pinned checkout launcher and `nix/runtime.nix` renderer.

The main WAV is finite, non-silent stereo 48 kHz float, with peak **-2.63 dBFS**
and a silent final half-second. The intended gap contains exact zero samples
from 16.962 to 18.911 seconds, after allowing for its fade edges. The exposed
diagnostic peaks at -9.09 dBFS and retains its clean source release.

The score contract checks 28 foreground syllables, fixed pitches/word spacing,
early-answer placement, stopped footsteps, identical cell source/gain and
duration. It failed before the new score existed, then passed. A dedicated
private server/PipeWire test passed loading interruption, replay, natural
completion, explicit stop and emergency stop, releasing all seven buffers,
the six-channel bus allocation and owned synths.

Read-only review confirmed source reuse and no inserted lead at the reveal. Its
required-source inclusion finding was fixed with a narrow Git ignore exception.
It also identified a listening risk: the cell's pitched bodies exceed the short
physical impacts in average energy, so the degree of discovery is a musical
question. The final foreground reduction addresses masking without changing
the cell itself.

`hinge-sixteen-bars-v1.json` and `hinge-v1-*.log` preserve source/audio hashes,
cue times, stage levels, checks and lifecycle evidence. This is an uncommitted
listening sketch; the main score and full-song arrangement remain available for
later integration after feedback.
