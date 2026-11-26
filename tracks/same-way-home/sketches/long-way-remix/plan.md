# Same Way Home — Long Way remix

## Design

The November 14 request grants broad artistic license for a complete remix with more structure, complexity, contrast and clarity. This is a new full listening version of the first song. The existing album selection remains the historical comparison until listening feedback chooses a version.

The chosen approach is a newly composed 128-bar arrangement at 116 BPM, built from this song's A–E–D identity, round monophonic bass, synthetic percussion, recorded Salamander piano and Hanami LoveSong DiffSinger source. Native SuperCollider voices and sampled source recordings allow one score to serve offline rendering and live playback. This choice makes the harmonic and rhythmic rewrite editable. The source recordings carry their existing credits. The current project launcher supplies the runtime.

The music moves from a close lamp figure into a defined bass/drum hook, breaks into brief edited responses, opens a close piano room, returns with a changed counter-line, and then withdraws into a spacious central scene. A new melody heard in that middle comes back over the final main hook. The ending resolves toward the original lamp figure and D foundation. Changes in density, register, voice ownership and ambience provide contrast. Reverb and echoes recede under attacks and become audible in gaps.

These are assistant compositional choices under the user's license. Existing attacks and the rounded bass character inform the revision. The new arrangement, voice placement and mix await listening feedback.

## Form

| Bars | Function |
| --- | --- |
| 1–8 | Close lamp motif, opening air and a gradual pulse |
| 9–24 | Main hook with a deliberate electronic groove, first sung phrase |
| 25–32 | Fractured response, selected 3+3+2 figures and a turnaround |
| 33–40 | Close lamp and singer room, relative-major light |
| 41–56 | Revoiced hook and answering counter-line |
| 57–64 | Half-time withdrawal and a short rhythmic hinge |
| 65–80 | Spacious piano/voice middle, new connected melody |
| 81–88 | Rebuild from the middle's rhythmic cell |
| 89–104 | Main hook and middle melody meet, high sung return |
| 105–112 | Short culmination and staggered release |
| 113–120 | Landing, progressively exposed lamp figure |
| 121–128 | Final voice echo and D-centered resonance |

## Implementation plan

The root agent integrates. Work is isolated on `codex/same-way-home-long-way-remix`. The new sketch directory owns the new code. Shared instruments, runtime files and other songs retain their current working state.

- [x] Compose `form.scd`. Export `~swrBpm`, `~swrBars`, `~swrSections`, and deterministic `~swrEvents`. Event time and duration use quarter-note beats. Pitches use MIDI. Sections use zero-based first/last bar boundaries. Check bounds, pitch content, bass/kick agreement in the main groove, foreground rests and ending.
- [x] Build `voices.scd` with `~swrDefinitions`, an array of SynthDefs. Develop the existing AM articulation, long body and spectral separation. Supply piano, slow pad, sampled vocal, vocal grains, tonal room, vocal room, drum room and master definitions. Reuse shared bass and drum definitions through the score. Compile every definition.
- [x] Build `score.scd` with a shared live/offline score, validated passage selection, explicit buffer ownership and clean shutdown. `SWR_SCORE_OSC`, `SWR_START_BAR` and `SWR_BAR_COUNT` support reproducible exports. Render a short hook transition and a middle/return passage before the full song. Adjust any measured mix or tail problems.
- [x] Render the full score with frozen sources and record hashes, timing, source credits, section levels, finite stereo audio, headroom and ending checks. Exercise live loading interruption, reevaluation, emergency stop and natural completion using the private audio runtime. Keep failed diagnostics.
- [x] Review the complete result independently, address concrete issues, record the experiment in KOL-13 and provide the full recording inline. Commit the remix-owned files and preserve all unrelated working changes.

## Review focus

Verify source pickups and sung pitch placement, dense-register masking, bass/kick onset agreement, effect tails across section boundaries, and buffer/group cleanup after repeated playback. Check technical behavior separately from musical acceptance.
