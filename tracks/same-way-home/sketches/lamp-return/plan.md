# Same Way Home — intimate lamp encounter

The user selected the tighter proposed structure and a close, intimate central encounter, and requested the complete updated song. This implements the five-part 160-bar form at 156 BPM. Written music lasts 246.154 seconds, followed by the established twelve-second release.

The opening teaches a walking cell and a delayed A–E–D lamp answer. The central passage restates that exchange nearby, with fewer voices, reduced stereo spread and shorter early reflections. The returning bass, drums and melody adopt the answer's spacing and contour. Four complete vocal statements mark the arrival, central reply, transformed return and farewell. The ending continues the walking pulse under E/A common tones toward Open Windows.

| Bars, zero-based | Role |
| --- | --- |
| 0–16 | Arrival, walking irregularity and first lamp answer |
| 16–56 | Reciprocal ritual, two developing groove waves |
| 56–80 | Close pause, lamp reply and gradual reconnection |
| 80–136 | Changed return, answer in the bass and percussion, one broad development |
| 136–160 | Final recognition, continued walking and E/A afterimage |

## Implementation steps

- [x] Create a separate `lamp-return` entry from the verified Cloud / Footwork lifecycle and rendering contracts. Reuse its current voices and samples.
- [x] Compose the five-part form, four vocal windows, specific call/answer cue, connected major harmony and transformed return. Retain the accepted 15 ms lead attack and round bass.
- [x] Add track-local close voice and tone returns, smoothly automate spatial focus through the encounter, and restore width across the returning groove.
- [x] Render the encounter and return as a short listening pass, then the complete song. Verify note/sample boundaries, motif transfer, vocal count, ordered processors, selected-passage playback and resource cleanup.
- [x] Check the complete stereo audio and decoded MP3, save source hashes and a Git checkpoint, mirror sources to the main checkout and update KOL-13.

The full source uses the same six sample indices as Cloud / Footwork. Event times and durations are quarter-note beats, source positions are seconds. `SWI_SCORE_OSC`, `SWI_START_BAR` and `SWI_BARS` select export. `~swiMakeScore` and `~swiPlay` retain the prior argument order with a new 160-bar default. Review the held bass overlap rule, exact call/answer timing, complete source crops, stereo focus automation and smooth final tail.
