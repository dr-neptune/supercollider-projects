# Things That Answer — full 3:30 listening draft

The user accepted the musical hinge (“yes!”), then requested the overall
structure, filled arrangement and 3:30 of music. This first complete draft
retains the accepted glass attack, FluCoMa transformation, household/street
sources and hinge. The 3:30 request replaces the previously proposed 5:08 length.

## Listen

- `renders/things-that-answer-full-song-three-thirty-v1.mp3`: 320 kbps listening copy.
- `renders/things-that-answer-full-song-three-thirty-v1.wav`: 48 kHz stereo float master.
- `sketches/full-song-three-thirty-v1.scd`: playable complete score; earlier scores
  and previews remain intact. Use the project Emacs helper's `C-c r` / `C-c C-s`.

| File time | Bars | Musical action |
| --- | --- | --- |
| 0:00–0:17 | 1–8 | Paper, latch, passing bus and the frozen street phrase locate the room; small glass fragments and a tentative walk gather. |
| 0:17–0:50 | 9–24 | Clear glass teaches the seven-note sentence. The reply establishes its timing over Cmaj9, Am9, Fmaj7(#11) and Cmaj9/E. |
| 0:50–1:40 | 25–48 | Three eight-bar waves develop the walking groove, key/paper offbeats and glass-to-street handover; Dm9 and G13sus add harmonic movement. |
| 1:40–2:13 | 49–64 | The accepted hinge: early answer, stopped steps, actual gap, close objects, and the same street recording exposed. |
| 2:13–2:54 | 65–84 | The street leads, walking returns, then one broad glass/street exchange gathers the objects before their activities separate. |
| 2:54–3:30 | 85–100 + release | Close glass and thinning steps; a last full sentence, open response space and continuing physical surroundings. |

Precise cues: the early answer is **1:51.69**, the expected missing step **1:52.07**,
the gap **1:56.21–1:58.28**, the street reveal **2:04.49**, the broad exchange
**2:29.32**, and the last sentence **3:14.83**. Its response slot begins **3:18.97**.

The focused question is whether the full street return and final unanswered
sentence now feel earned over the longer span. Approval of the hinge is actual
user feedback; musical acceptance of this new surrounding form is pending.

## Composition and preservation

The sentence remains **Dore milasi domi**, C4 D4 | E4 A4 B4 | C4 E4. The affirmative
reply **Domi milasi dore** exchanges the pronoun contours; its meaning is *You
love me*. Both retain onsets `[0,1,2.5,3.5,4.5,6,7]` in beats. Partial cells are
musical fragments without an assigned translation.

Harmony and bass use the existing glass recording slowed and softly enveloped.
Walking retains alternating late steps (0.055 beat), recognizable cuts and varied
levels. Key/paper figures acquire a few extra accents at wave endings. The peak
adds a second lower-level key/paper layer to emphasize those same accents. This
is an orchestration choice; its musical balance needs listening feedback.

Every musical event and room automation of the accepted hinge is inserted at
beat192. The last preceding chord releases roughly half a second into the hinge
entrance, connecting the sections. Thus event preservation does not claim an
identical isolated waveform at that boundary.

The frozen `samples/hinge-v1/street-cell.wav` is already present at the opening.
All eighteen placements use the same file, rate, initial frame, routing and 0.45
gain; no new foreground sentence is inserted at the hinge reveal. The final
learned reply has neither a newly scheduled lead nor a frozen street sentence.
Background objects can continue independently. Source credits and CC0 license
details remain in `samples/credits.md`; no new recording or engine was acquired.

These surrounding harmonic, density and ending choices were delegated to the
assistant for this draft. They are not additional claims about the album's
characters sharing a literal language.

## Rendering and evidence

100 bars at 116 BPM occupy 206.896552 seconds. Add 0.35 seconds of lead and
2.753448 seconds of release for exactly **210 seconds**. The existing room fades
for 2.5 seconds. The NRT server's extra 32 silent block frames were removed;
no musical event or effect tail was shortened. Common post-render gain is 1.0.

The full mix is finite, non-silent stereo 48 kHz float, peak **−2.88 dBFS**, RMS
**−20.38 dBFS**, with exact silence in the last 200 ms. The gap contains exact
zeros from 116.272 to 118.221 seconds after fade margins. The decoded MP3 has
exactly 210 seconds of audio, peak **−2.88 dBFS**, and the same clean ending.

The new arrangement contract failed before implementation, then passed. It checks
duration, fixed-pitch statements/word spacing, unchanged hinge events, identical
street-cell gain, gap, no newly inserted reveal lead and final response space.
Additional 44.1/96 kHz cases use arbitrary live buffer IDs, buses and group IDs
and check rate-aware FFT compensation and ownership/routing. Full frozen-source
render, source identities, section levels and actual test logs are recorded in
`full-song-three-thirty-v1.json`. The dedicated private-server playback test passed
loading interruption, reevaluation, explicit stop, natural completion of the full
210-second score and emergency stop. Every stop released all owned synths,
seven buffers and the six-channel bus allocation. The original handover,
FluCoMa and hinge score contracts also passed again without altering those sources.

A fresh read-only review found no important static defect. It identified the
deliberate extra peak accents and pre-hinge chord release as musical checks;
neither was represented as having been heard. Technical verification does not
replace the user's listening response.

Offline export: set `TTA_FULL_SCORE_OSC` and run this saved sketch through
`bin/sclang`. Render with the project's filtered `nix/runtime.nix` server at
48 kHz, float WAV, two outputs and 32-frame blocks. Frozen sources, the exported
OSC and raw render are retained in the evidence manifest's run directory.
