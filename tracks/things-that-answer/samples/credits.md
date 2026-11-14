# Things That Answer sample credits

All eight source recordings link **CC0 1.0** on their Freesound source pages.
The downloaded files are public **HQ MP3 previews**, not the original uploaded
WAV files. Decoded and processed WAV containers retain that preview quality.

| Recording | Creator | Use in the first draft |
| --- | --- | --- |
| [spoon tapping glass.wav](https://freesound.org/people/Eneasz/sounds/206066/) | Eneasz | A single impact at 0.6255 seconds is cropped, its ring measured at 2008.3008 Hz, then playback-rate tuned to the Solresol notes |
| [Keys.wav](https://freesound.org/people/MootMcnoodles/sounds/426336/) | MootMcnoodles | Small rattle fragments between and around words |
| [DoorLatchClick.wav](https://freesound.org/people/chewiesmissus/sounds/213394/) | chewiesmissus | A room-boundary accent before the glass takes over |
| [Paper Rustle](https://freesound.org/people/BenjaminNelan/sounds/353125/) | BenjaminNelan | A quiet opening gesture and a slowed breath-like transition |
| [footsteps.wav](https://freesound.org/people/freefire66/sounds/175954/) | freefire66 | Eight isolated sidewalk steps with small rate and placement changes |
| [Bus passing by.wav](https://freesound.org/people/Ryding/sounds/110130/) | Ryding | A selected passage from source seconds 17–25, faded beneath the final phrase |
| [Glass Bell.WAV](https://freesound.org/people/Joedozer/sounds/396423/) | Joedozer | Retained alternative, not used in the rendered draft |
| [Footsteps_Walk.wav](https://freesound.org/people/Nox_Sound/sounds/490951/) | Nox_Sound | Retained hard-surface one-shot alternative, not used in the rendered draft |

License: [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/).
Source titles, creator names and links are retained even though CC0 does not
require attribution.

`../docs/household-sourcing.json` and `../docs/street-sourcing.json` record source
pages, preview URLs, quality, license verification and SHA-256 hashes. Household
source-page HTML is retained beside its recording as evidence. Household WAVs
are unprocessed decodes of the corresponding MP3 previews.

`prepared-v1/preparation.json` records the exact crops, sample-rate conversion,
filters, fades, gain changes, ring measurement and derivative hashes. Required
prepared sources are mono 48 kHz floating-point WAVs. Playback envelopes and
phrase processing are defined by the track's current SuperCollider score.

No sample or generated-speech service credentials were used. The electronic
reference is the repository's existing `swhElectronicNote` voice.

## Recorded hinge derivative

`hinge-v1/street-cell.wav` combines the credited glass, keys, latch, paper and bus
into one two-bar recording with a full release. It carries the seven fixed
Solresol note events from the outset. The separate walking part uses the
credited sidewalk source. The same cell is reused unchanged in the hinge's
opening and reveal; `hinge-v1/body.wav` is a same-gain diagnostic stem.

`../docs/hinge-street-cell-v1.json` preserves source/derivative hashes, exact
processing and trim settings. `../sketches/hinge-street-cell.scd` is its pinned
offline preparation score. No additional external recording or license was
introduced for this derivative.
