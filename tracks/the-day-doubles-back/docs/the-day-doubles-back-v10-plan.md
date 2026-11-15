# Sunlit form V10 implementation plan

The user accepted the V9 bright freak-folk direction and requested a three-minute expansion with ornate structure, more tape cuts, evolving feedback and interesting bass including possible sub bass. The source is the current chat response on November 14, 2026.

Execute in this session using the existing track render and lifecycle harnesses. Use the executing-plans skill with the project listening workflow. Preserve source-bound evidence for each render.

## Musical choices

Retain V9's harp, plucked string, short percussion and vowel voices. Keep the 108 BPM pulse and D-centered open harmony. Adapt the project's round bass into a retriggered monophonic low voice, with varying decay and occasional octave answers. The exact form, bass notes and effect movements are assistant choices.

## Files and sequence

- [x] Create `parts/sunlit-form-v10.scd` from V9 with an expanded score, a sub-bass bus and automated tape/feedback processing. Include a short bass preview export mode.
- [x] Freeze inputs and render a short in-context bass passage in its own run directory. Check audio, notes, tails and bass levels. Present it while completing the arrangement.
- [x] Render the complete 180-second form, preserving V9 and V7 sources. Inspect the full audio, section activity, note releases, automation, low-end stereo correlation and true peak.
- [x] Run isolated loading, reevaluation, manual stop, emergency stop and full natural completion checks. Verify all owned resources are released.
- [x] Point `score.scd` to V10 and verify its export against the checked arrangement. Update studio state and Linear with actual checks, source hashes and pending listening status.

## Form sketch

The composition occupies 312 quarter-note beats, about 173.5 seconds, followed by a release to exactly 180 seconds. The recurring material expands through a sparse 12-beat opening, a 48-beat theme, a 24-beat uneven-meter bass passage, 12 beats of tape collage, a 36-beat augmented theme, 24 beats of suspended feedback, 36 beats of interlocking reprise, an 18-beat fragmented bridge, a 48-beat full return, and a 54-beat decaying reprise and coda.

## Verification focus

Check identical core voice definitions, intended pitch/rhythm transformations, monophonic bass scheduling, finite bounded feedback, non-overlapping tape gestures, release times before group teardown, sample provenance, exact final duration and main-entry equivalence. Existing tests of prior versions only describe those prior sources. Musical acceptance of V10 comes from the user's next listening response.

## Outcome

The initial sub-bass check prompted the user to request more sub weight. The final direct sub return is 1.68, a 4.506 dB increase. The final source and full audio are verified in `tracks/throat-current/renders/2026-11-14-sunlit-form-v10-weighted-z1e3ncao`. Full-song musical acceptance is pending. An independent read-only review found no actionable technical defects in the initial V10 source. A source-delta check confirmed the final revision changes only the sub gain default.
