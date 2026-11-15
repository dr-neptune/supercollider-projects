# Full-song integration of the accepted gentle bloom

The user said “sounds great! Let's make the whole song :)” to the calm pad
audition. Promote that exact engine and pitch weighting into the existing
104-bar, 72 BPM song, preserving the previous full version and all sketches.

The main musical question is whether its accepted warmth stays relaxed over
the whole journey. The section presence curve is an assistant choice: seed 0,
roots .25, branches .45, pollination .50, clearing .12, canopy .70, bloom 1,
dispersal .40. Reach 1 at bar 77 before the bloom; fall to .16 at bar 101 and
zero at bar 103. Six-second smoothing keeps these changes gentle.

1. Reuse the accepted calm SynthDef verbatim in parts/. Add a shared score
   wrapper after the existing form; route its layer on owned bus+14 inside
   the player's existing sixteen channels. Preserve original source IDs,
   notes and controls, adding native growth automation only to the new layer.
2. Preserve historical auditions with an explicit, scoped opt-out before
   loading the updated main score. Capture that flag in the score builder.
3. Freeze the native growth trace with the full render inputs. Render the
   complete song and match its active level to the earlier accepted full mix.
4. Verify full/preview structure, native control routing, actual audio,
   release, and scoped live stop/reload lifecycle. Use a fresh read-only review
   of the integration. Record exact source hashes and scope in Linear KOL-47.

The integrator owns score, parts, historical wrappers, renderer and notes.
The test worker owns the new bowed-full test and isolated lifecycle evidence.
Concurrent unrelated music and workflow work remains outside this change.
