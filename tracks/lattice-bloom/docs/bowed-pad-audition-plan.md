# Bowed warmth and interdependent motion — short listening pass

User chose the proposed bowed warmth plus interdependent motion after accepting
the full song and publishing cf02194. This is an authorized listening sketch.

Audible question: does the bloom gain a richer living body while keeping its
warm, open identity and the clarity of the glass melody?

Compare bars 81–88 at 72 BPM, preceded by four rendered bars to establish the
room. Crop the common pre-roll and keep the complete release. A and B use the
same reconstruction, notes, timing, choir and global effects. Neither is
described as an exact crop of the earlier six-minute recording.

The candidate adds the already credited Ironface C3 loop as a soft bowed body
and long overlapping grains, following each existing pad note's envelope.
Native Orca shares a fixed budget of 35 activity units between the five current
chord tones, handing it on every seven beats and smoothing it over 2.5 seconds.
This slips against the eight-beat harmonic fields. Grain position and colour
follow that activity; pitch remains tied to the written chord.

Implementation choices: roughly 0.5–0.65 second grains, gentle independent
source-position drift, a present narrow body with a wider grain surface, and
bounded low-pass colour. These are assistant choices for the audition.

1. Build and check actual native growth output: constant budget, five states,
   exact slow timing, deterministic replay and editable-table causality.
2. Add a separate offline bowed pad definition and score wrapper. Leave the
   accepted score, voices, player, Orca theme and runtime untouched.
3. Render control/candidate full mixes and pad solos in distinct paths with
   frozen inputs, then match full-mix listening levels over the eight bars.
4. Check channels, finite samples, duration, headroom, release and unchanged
   non-pad dry backing. Present the in-context A/B and optional pad solo.

The independent grid task owns only its builder, grid, trace and native test.
The integrator owns the bowed engine, audition wrapper, render/check harness
and evidence. No new sample download or plugin is needed for this pass.
