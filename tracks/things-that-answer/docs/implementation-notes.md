# Things That Answer first listening draft

The user approved the composition proposal and requested a draft plus online
samples. Follow the first eight-bar listening pass before arranging the complete
five-minute form. The full proposal remains in
`tracks/solresol-demo/docs/composition-plan.md`.

- [x] Find and download licensed household and street source recordings.
- [x] Prepare a tuned glass hit and supporting object/footstep/bus excerpts.
- [x] Render the eight-bar handover and a matching solo sampled phrase.
- [x] Check phrase notes, comparable voice levels, peaks and complete releases.
- [x] Exercise new sample loading, replay, interruption and emergency stop.
- [x] Save source credits, render evidence and current direction in Linear.

Ruling: this is a listening sketch in its own new track directory, within the
shared checkout. Existing engines, active scores and editor buffers stay intact.
This follows the project's concurrent-sketch workflow and keeps current pinned
packaging available without copying another chat's unfinished changes.

Ruling: source downloads are Freesound HQ MP3 previews. Their decoded WAV files
retain that preview quality; provenance records distinguish them from originals.
The short spoon-on-glass source is preferred to the alternative glass bell,
whose high modes and repeated impacts make the phrase harder to isolate.

Implementation: native PlayBuf sample voices, the existing electronic reference,
and a short shared room. Keep the exact seven note onsets and two-bar word
spacing of the approved sentence demonstration. Use one score generator for
live and offline playback; each live run owns its group, buses and buffers.

Verification: both 20.9027-second WAVs passed technical audio checks; all 28
foreground pitches matched; comparison levels differ by 2.27 dB. Contract and
clean dedicated-server lifecycle tests passed, including interruption during
loading, replacement, natural completion, explicit and emergency stop. Read-only
review found no important issues. The full arrangement awaits listening feedback.
