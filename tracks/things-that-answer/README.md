# Things That Answer

The user prefers peak-focus B and its expansive reverb. The current listening
experiment adds slow wet-tail colour and width movement around the same peak.
See the [living-reverb comparison](docs/living-reverb-v3.md) and play
`sketches/living-reverb-v3.scd`. Candidate audio is
`renders/things-that-answer-full-song-living-reverb-v3.mp3`; accepted B remains
the control until feedback on this motion.

The accepted complete draft is backed up in Git at **006d44b**. The accepted
peak-focus version is a refinement around2:29: lower key/paper accents
and a quiet wide return near the word gaps. See the [A/B guide](docs/peak-focus-v2.md)
and play `sketches/peak-focus-v2.scd`. Its full audio is
`renders/things-that-answer-full-song-peak-focus-v2.mp3`; Git **5eb9b95** preserves
this accepted peak version.

The current listening draft is the **complete 3:30 song** at 116 BPM. The user
accepted the hinge and asked for the surrounding song to be filled in. See the
[full form, cue times and rendering notes](docs/full-song-three-thirty-v1.md).
Listen to `renders/things-that-answer-full-song-three-thirty-v1.mp3` or the
48 kHz floating-point WAV of the same name. Play the saved
`sketches/full-song-three-thirty-v1.scd` with the project helper. Its new form is
100 bars plus release; this supersedes the older proposed five-minute length.
The new surrounding arrangement awaits listening feedback.

The **accepted 16-bar musical hinge** has call/reply, an early
answer, stopped footsteps, a real gap and the street phrase exposed. See the
[listening guide and cue times](docs/hinge-sixteen-bars-v1.md). Main audio:
`renders/things-that-answer-hinge-sixteen-bars-v1.wav` (37.454 seconds).
The saved playable sketch is `sketches/hinge-sixteen-bars.scd`.

The latest listening alternative uses **FluCoMa 1.0.10** to turn the glass tails
toward the street recording. See [the comparison and exact settings](docs/flucoma-glass-street-v1.md).
The matched 12.794-second previews are `renders/things-that-answer-glass-street-before-v1.wav`
and `renders/things-that-answer-glass-street-after-v1.wav`. The new playable
sketch is `sketches/flucoma-glass-to-street.scd`.

The user approved that sound and the musical hinge. The earlier
[structural proposal](docs/structure-proposal-v2.md) develops a return that reveals
the opening street sounds were already carrying the refrain. The current 3:30
draft retains that idea and the hinge, with a shorter surrounding form.

The original `score.scd` remains the first listening draft for the Solresol and musique concrète plan.
The user selected household objects and street sounds. The five-minute form is
still a proposal; this score implements the first **eight-bar handover** so the
sample voice can be judged before expanding the arrangement.

The phrase is **Dore milasi domi — I love you**, with the same seven notes and
word spacing as the earlier sentence study: **C4 D4 | E4 A4 B4 | C4 E4**. Four
two-bar statements play at 116 BPM. A 0.35-second lead-in and four-second release
bring each preview to 20.9027 seconds.

| Entry | What to listen for |
| --- | --- |
| 0.35 s | The existing electronic voice states the sentence; a quiet paper gesture locates the room |
| 4.49 s | A recorded spoon-on-glass strike takes over all seven note events |
| 8.63 s | Sparse sidewalk steps and key rattles enter around another glass statement |
| 12.76 s | The last glass statement begins; a bus passage swells in from 13.90 s |

Listening question: **does the glass carry the same recognizable sentence while
still feeling like a physical object?** The particular crops, tuning, sparse
rhythm, stereo placement and short room are the assistant's musical choices for
this first pass; their musical fit awaits the user's response.

## Listen and play

- `renders/things-that-answer-handover-eight-bars-v1.wav`: complete scene.
- `renders/things-that-answer-handover-melody-only-v1.wav`: identical electronic
  and glass foreground, timing, levels and room, with scene sounds removed.

Open the saved `score.scd` and use the project Emacs helper's `C-c r` to restart
and play. `C-c C-s` stops. The saved sketch
`sketches/handover-eight-bars.scd` loads the same entry point. In a running
interpreter, `~ttaPlay.("solo")` plays the foreground version and
`~ttaStop.value` stops the audition. Replaying replaces only this track's owned
resources.

Offline export uses `TTA_SCORE_OSC`; `TTA_VARIANT=solo` selects the foreground
version. Use the checkout's `bin/sclang` and pinned `scsynth -N` with stereo,
48 kHz WAV float output. No new engine or runtime dependency was added.

## Sources and implementation

[Sample credits](samples/credits.md) link all eight CC0 recordings, identify the
six used sources and distinguish HQ MP3 previews from original uploads. Source
recordings remain beside the prepared palette. The glass is pitched by sample
playback rate from its measured 2008.3008 Hz ring; its impact and other resonances
remain part of each note. Keys, steps, paper, latch and bus are scene material,
not assigned additional Solresol translations.

The native sample voices use the same score generator in live and offline
playback. A live run owns one source group, one stereo bus and six buffers,
including its asynchronous loading and cleanup. Existing track scores, the
electronic reference voice and the original Solresol demonstrations remain
unchanged.

The source proposal is `../solresol-demo/docs/composition-plan.md`.
[KOL-36](https://linear.app/kolmogorov/issue/KOL-36/track-proposal-things-that-answer-solresol-and-musique-concrete)
tracks the composition; the earlier demonstrations remain in KOL-33.

## Technical evidence

`docs/handover-eight-bars-v1.json` records source/audio hashes and measured checks.
Both previews are finite non-silent stereo float audio, with peaks about
-12.6 dBFS and a silent final half-second. Frequency checks matched all 28 phrase
notes. Reference and glass foreground RMS levels differ by 2.27 dB, within the
three-decibel comparison tolerance. The score contract checks exact word timing,
pitch sequence, instrument handover and mix/solo foreground parity.

Dedicated private-audio tests also passed interruption during loading, replay,
natural completion, explicit stop and emergency stop. All owned synths, buses
and buffers were released. `docs/v1-lifecycle.log` preserves the clean test run;
the other `docs/v1-*.log` files preserve compilation, score and render checks.
Rebuilding the prepared sources requires the auxiliary versions pinned in
`parts/requirements-preparation.txt`; normal playback uses only SuperCollider
and the supplied WAVs.

These checks establish technical behavior; the first listening draft remains
uncommitted and awaits musical feedback. Full-song composition and final album
placement follow the short listening passes in the plan.
