# Interlude scenes — short V10 audition

User likes compact V9 and requests a GitHub checkpoint followed by psychedelic
rock/folk-style interlude experiments, referencing Olivia Tremor Control.
Source: `chat:2026-11-14-v9-really-dig-save-github-try-interludes`. V9 realization
accepted as baseline, decision1123b6a2aa05417f8b9a702d3b4a4eb5.

Checkpoint completed before new music edits: GitHub commit
`ff7abf64a5e775b06c34224e45c20aff271887fe`, branch
`codex/haunted-two-step-v9-checkpoint-20261114`.86 source/note/docs files;
private audio/renders/config stay local, shared checkout/index preserved.
App connector was unavailable; existing Git transport used with the installed
credential helper via command-only override of its stale path. Remote verified.

Research: the band's own [Black Foliage liner notes](https://oliviatremorcontrol.bandcamp.com/album/black-foliage-animation-music-vol-1)
describe extracting and reshaping their songs into connected miniature
interludes; their [Tape Op interview](https://tapeop.com/interviews/17/olivia-tremor-control)
discusses layering, splicing and using incidental recorded textures. Our
interpretation: family resemblance, dramatic changes of texture/scale/room,
and a recognizable detail carrying over the join. No album audio used.

One audible question: do small, song-derived scenes enliven the transitions
without interrupting the accepted groove/form? Authorized listening spike,
not integration into score.scd or replacement of the accepted V9 master.
Keep96bars/132BPM, same main notes, sounds, warp and return. No engine/source
library acquisition. Exact scene processing/levels are assistant audition calls.

1. **Reverse postcard**, bars23–24 into dub25: replay a four-bar subject recording
   backwards at2x (octave up), slightly wandering/darkened, with a small room.
2. **Pocket fairground**, bars31–32 into development33: existing slosh excites
   F#minor7 resonators; short octave-related grains of the subject and a few
   existing CC0 latch clicks create a miniature percussive world.
3. **Tape trapdoor**, bars47–48 into warp49: the existing kit slows/pitches down,
   with a faint reversed subject halo and filtered air, handing off to the
   accepted half-speed warp. The later warp/return itself stays as source.

All scenes2bars/3.636s; native returns have2.6s release. Duck the recorded bed
only during those scenes (A0.56/B0.45/C0.40,20ms smoothing); restore full source
at each landing. Native sources: V9 master/direct-fugue/core/shaker stems and
existing prepared CC0 latch. Normalize extracted source snippets; calibrate scene
RMS against its source window (A−3dB/B+1dB/C−3dB). No raised whole-song fader.
Render full-context alternative once; derive matched8bar previews21–28,29–36,
45–52 (all scenes begin3.636s, handoffs7.273s). Each preview20ms entry/150ms
edited exit, plus separate references, A/Bs and montage. Report each uniform
gain compensation; matching does not imply musical acceptance.

Compile/render actual native objects and reference/ducked bed through bin/sclang
and filtered runtime, in a unique frozen run. Verify checkpoint/source identities,
actual scene/control times,6 buffer allocations/frees, finite effects, additive
mix, constant timeline, original bed identity, bounded changes outside the
declared windows/returns, matched passages,48kHz/stereo/durations/headroom and
full quiet ending. Keep all logs/takes and generated samples/credits locally.
No new live/routing framework, unsupported studio-tier or full-song acceptance
claim. Update README/state/Linear with results and checkpoint; user chooses
which scenes to integrate after listening.

Execution: first native pass `interludes-v10-qlpe1miw` compiled/rendered but the
pre-onset check found0.40–1.01ms early output because ordinary Out writes at
control-block boundaries. Scene outputs now use OffsetOut for scheduled sample
placement; reference bed unchanged. Failed source/raw/logs retained. Rerun the
actual native export and checks; do not attribute the first take's evidence to
the corrected scene source.
