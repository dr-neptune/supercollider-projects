# Eight-bar cohesion audition

User feedback: full V1 melody feels misaligned; requests a theoretically clearer arpeggio/progression and more space in the beat. Source: `chat:2026-11-08-full-v1-misaligned-melody-arpeggiation-more-space`.

Audible question: does a repeated chord-tone sentence with fewer competing drum/bass gestures make the same loose, dirty groove feel joined to the pitched parts?

Assistant composition choices: two bars each F#m7 → Dmaj7 → Amaj7 → E(add9), all from F# natural minor/A major. Explicit root bass; close pad voicings. Six chord-tone notes per two-bar field with the same rhythmic shape, anchored downbeats, delayed off-beats and breathing gaps. This is a short listening alternative, not an accepted whole-song replacement.

Keep selected actual V3 drum events at their existing times, amplitudes and sample controls; remove other hits. Re-render using retained original SynthDefs, unchanged V2 drum wear and selected original V5 added-kick events/settings. Keep dark selective dub throws. Bass decreases from32 to12 notes; melody attack stays23ms, release decreases360→120ms, sends decrease; pad dry releases complete before the next chord. Replace recirculating melody echo with one dotted-eighth reflection and a shorter lower-level room.

Render stages: frozen actual V3 OSC subset → six-channel original engine; unchanged V2 wear; selected actual V5 kick treatment; sparse derived drum source; new eight-bar pitched sketch; independent original full-V1 bars9–16 for same-passage comparison. Preserve every run's inputs/logs/scores/outputs and hash provenance. Match active-passage RMS with one recorded gain per mix and a common peak ceiling; stems share their mix gain.

Checks: actual retained-event/control identity; selected kick identity; no new drum hits; chord/arpeggio/bass pitch classes; downbeat anchors and dry pad release before changes; actual compiled OSC buffer load/free/routing; expected48kHz/channel count/duration; finite, non-silent samples, headroom, quiet endings and consistent stems. Scope: offline audition only. No live lifecycle or full-song integration claim. New harmonic/timbral/density choices await listening.

Completed take: `renders/cohesion-v2-9jb9q948/`.80/175 retained percussion hits (16kick,16snare,8clap,32hat,4break,2open hat,1key rattle,1ghost); all selected hit controls/times and16 selected original V5 kick-treatment events verified identical.24 arpeggio,16 pad and12 bass notes; actual pitch classes, downbeat anchors and dry pad ending checks pass. Five native offline render stages completed with successful inspected logs. Delivered stereo48kfloat22.096s mix peaks−1.87dBFS and ends quietly;44.992s comparison starts its new pass22.896s/music23.246s. Raw candidate+1.807dB/reference+.475dB gains match active RMS. Pitched/FX diagnostic includes selected drum dub echoes and is not a pure melody solo. Full source/frozen-input hashes unchanged at verification. No listening acceptance inferred.

Retained initial preparation diagnostic: `renders/cohesion-v2-fxmyqqwk/`. Matching drum roles by event time alone failed when a hat and break shared the same onset. Added sample-buffer identity to the match; the subsequent successful take verifies exact selected events. The initial run produced no audio. No old score or event timing was changed to address that preparation error.
