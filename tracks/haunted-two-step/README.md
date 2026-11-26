# Haunted Two-Step

**Final version approved November 26, 2026: V18, 3:05 at 132 BPM.**
[Listen to the final MP3](renders/haunted-two-step-final.mp3) or
[download the 24-bit, 48 kHz stereo WAV](renders/haunted-two-step-final.wav).
These files are byte-identical copies of the full V18 draft the user selected.
The original run and earlier alternatives remain available.

The user heard the low/high theme connection, liked this version and explicitly
chose it as the final song. [Final-version record](docs/final-version.json)
identifies the exact audio, listening decision, source inputs and fresh checks.
The full arrangement, mix, transitions and ghost accents are accepted together.

## Selected full song (V18)

Play `renders/carriage-draft-v18-u34vbm4w/haunted-two-step-v18-full.mp3` or
the adjacent 24-bit WAV. `theme-in-dub-and-return.wav` pairs two four-bar
excerpts from the full master.

The low F♯–D–E–C♯ at 0:44 gets a distant two-note answer. The theme returns two
octaves higher at 2:26 over a held A, followed by the middle voice's F♯–C♯
leap. The song includes the accepted cackle and platform space in bars 37–44,
two cycles of 3+3+2 rim accents from 1:42, a close return at 1:57 and a stereo
reply at 2:06. The kit rim plays twice at the beginning and once after the final
cadence.

Build from this checkout with `sketches/render-carriage-draft-v18.py` using the
project's scientific Python and native offline runtime. The renderer uses
retained song prints identified in the run's `inputs.json`. The written
counterpoint is in `parts/carriage-form-v18.py`. Full-mix and decoded MP3
checks are in `verification.json`. A separate audio check verified the marked
note pitches, all six rim accents and the accepted cackle inside the master.
The 185.14-second master measures −18.0 LUFS and −2.8 dBTP, confirmed again
at finalization. Source and arrangement evidence is preserved in `docs/final-v18/`.
Rebuilding requires the retained audio inputs and private kit; a source checkout
alone does not contain those recordings. `score.scd` remains the historical V9
offline exporter; use the final recordings above for the selected song and the
V18 Python renderer for its assembled arrangement.

An original **haunted two-step track at 132 BPM**, developed in eight-bar passes
after the user chose
haunted two-step and singled out the shuffling drums in Burial's *Archangel*.
The label and album placement are provisional. The user found the first take
too electro, precise and clean, and asked to muddy it up. Worn V2 was “closer”;
the user then requested looser drum timing/dynamics on the same eight bars.
The muddy production is retained as a direction. V3 also sounded better to the
user, who requested effects atop that groove for a more pronounced character.
The V4 dub effects were then accepted (“this sounds great!”), followed by V5's
filthier kick (“That sounds great!!”). The accepted eight-bar palette is now
the basis for the compact fugue-led arrangement below.

## Historical audition — Phantom train reflections

The user likes the song and wants a ghostly sense of distance. Some reverb
reminds them of a low bitrate encode. Decision `130bd982ad3d484c9b242371ffd00e88`
records the open question of reverb character.

V15 uses bars 37–44 of the V14 development section. The original fugue body
and effects are available separately in the V9 blend recording. Reduce the
printed effects by 8 dB, the shared room by 9 dB and the Rainbow by 3.5 dB.
Add a 48/75 ms stereo reflection and a 1.35 s room. Selected held-note endings
feed two quieter echoes across the stereo field at 341 and 568 ms. All input
audio comes from this track's existing recordings.

In `renders/phantom-platform-v15-wple1f19/`, play
`current-then-phantom-platform.wav`. Each pass is 14.55 s, with the revision at
15.30 s. Both stereo 48 kHz PCM24 excerpts measure −17.3 LUFS after a +0.2 dB
comparison trim. Revised peak is −3.0 dBTP. The native render includes four
bars of preroll. Source hashes, reconstruction check and levels are in
`verification.json`. The revision is an eight-bar audition.

## Previous full mix — V14 whole-song level rebalance

User reports sudden drops/gains throughout the song and asks to normalize/fix
the mix. Decision `cb8ea46b17a34605a98754a2aed21023`, source
`chat:2026-11-14-whole-song-sudden-drops-gains-normalize`. Whole-song level
consistency is reopened; preserve the notes, groove and accepted warp character.
This feedback does not separately accept the V13 dub revision.

Diagnosis in V9: groove−19.33dBFS RMS, dub−28.43, development−20.04;
simultaneous section gain changes plus thinned voicing caused a9.17dB active
section range and10.22dB adjacent-bar jump. Arrival was−33.59dBFS RMS and the
full kit entered abruptly. Peak normalization alone would retain those gaps.

V14 re-renders the same recorded fugue/core/shaker through the retained native
DSP with revised gain cues and180/220/300ms core/shaker/music smoothing,
300ms FX-level smoothing. Raises arrival/dub/warp, restrains full-kit sections,
reduces beat cutouts and the pre-return full mute. The existing kit fades up
across the last two arrival bars on its original sample clock. No note, engine,
rhythm pattern, pitch, filter/warp setting or sample replacement.

The full audition includes the accepted V12 warp tape gesture with linked
first-image−1.6dB/answer+1.4dB rides, and the provisional V13 gentler dub gesture.
Those are explicit mix choices under the latest whole-song request. Original
V12/13 files and the V9 GitHub checkpoint remain intact. Apply one constant
master trim+1.3dB to reach−18.0LUFS; no fast AGC, limiter or blanket compression.

Final run `renders/mix-levels-v14-lbuv3i3a/`, prefix
`haunted-two-step-mix-v14-`:

- `full.wav` / `full.mp3`: entire96bar/132BPM song,185.135s with natural tail.
- `dub-boundary-before-after.wav`: bars21–28, V9→V14,0.8s gap. Revised pass
  begins15.345s; dub doorway18.982s, dub landing22.618s. Also
  `dub-development-before-after.wav` and `warp-boundary-before-after.wav`.
- Reference gain+0.8dB, new mix0dB: matched by whole-song integrated loudness,
  not separately per excerpt/section. This preserves the changed internal level
  relationships for comparison. Stems and `three-boundaries.wav` retained.

Measured V9→V14: active-section RMS span9.17→2.56dB; largest active adjacent-bar
change10.22→3.25dB; arrival→groove bar step13.10→1.51dB; loudness range10.5→5.0LU.
True peak−2.8dBTP. New section RMS: arrival−24.59, groove−18.86, dub−21.30,
development−19.15, warp−20.42, return−18.74, dissolve−21.34dBFS. Numerical
continuity targets passed; these measurements do not establish musical fit.

Independent full-song verification:56 frozen/current inputs,61 actual control
events,3 buffer loads/frees; unchanged source audio/473-note map, exact
half-speed/return phase times, additive stems(max error6.24e−8), bounded
transition edits,14 stereo48k float WAVs, durations/finite audio/headroom/tail,
fresh loudness scan, MP3 decode and original V9/warp identities. Retained note
recording used; original guide synthesis and its historical V9 tests were not
rerun. No live/plugin/routing lifecycle change. See run
`input-manifest.json`, `verification.json`, `checks/integration.json`.

Earlier trials retained: `mix-levels-v14-zwmpqj37` failed a4.86dB warp-image
step; `mix-levels-v14-ch9xmtum` passed active-section targets but still had
a4.84dB arrival step. Exact reports retained. The plan draft says5.02dB for
the latter; this is a documentation estimate error, corrected by the measured
4.8417888684dB in `arrival-target-failure.json`. Final source snapshot preserved.
Plan/results: `docs/mix-levels-v14-plan.md/json`; source/checkers in `sketches/`.
Current score.scd remains the saved V9 entry; new full mix is a separate listening
version awaiting feedback. Question: do the sections now flow without distracting
volume jumps?

## Previous audition — V13 dub continuity; V12 warp accepted

User: “the warp sounds great, the into dub is maybe a bit too much of a drop.”
Accept the specific V12 warp-fold transition (decision
`2368c21193f64f3aadf9fe00d2733ab8`); preserve its exact audio/timing/balances.
Reopen only the dub doorway's energy loss (decision
`fc895872297a42bcb676eca073139818`), not the accepted V9 dub section or all
reversal. Source `chat:2026-11-14-v12-warp-great-dub-too-much-drop`.

V13 keeps more forward fugue and groove under the exact same reverse cue:
drum floor60→92%, music10→68%, duck entry0.160→0.455s, recovery0.100→0.200s;
reverse print5dB quieter. These related mix choices are assistant proposals.
No note/source/engine/effect change. Same bars21–28, edit23–24 into25.

Run `renders/interlude-dub-v13-audixx9w/`, prefix
`haunted-two-step-dub-v13-`: `continuity.wav` (14.545s),
`v12-reference.wav`, `before-after.wav` (29.891s, old→new with0.8s gap),
`bed.wav`, `reverse-solo.wav`. Scene begins3.636s/lands7.273s per pass; revised
pass starts15.345s in A/B. Levels matched: previous V12 at0dB, V13+0.07583dB;
no ceiling attenuation. First interlude bar RMS+1.539dB versus previous edit
at matched whole-passage level. Candidate peak−3.346dBFS.20ms entry/200ms
editorial exit fade. Listening question: does this keep enough momentum?

Unchanged native V12 engine compiled/rendered for this short pass;1 tape node,
5 buffer loads/frees checked. Reference/bed playback exact; raw reverse signal
sample-identical to V12 before gain.5 delivered48k stereo float WAVs verified
for duration/finite non-silent audio/headroom/zero endpoints. Frozen/current
inputs, bounded edit, seams, accepted warp and V9 score/arrangement/master
identities checked. See run `verification.json`, `input-manifest.json`,
`delivery-check.json`; plan/results `docs/interlude-dub-v13-plan.md/json`.
Private own-song print rights retained from V12. No full-song integration or
live lifecycle test; V13 is awaiting listening.

## Previous audition — V12 warp accepted; dub energy revised

User asks to continue the transition pieces after the harp rejection. V12 uses
this song's accepted V9 fugue + shared-room + Rainbow prints at their existing
relative levels. Stereo/native pitch and playback speed are preserved; the
edits introduce reversal and fades. No new instrument or added granular,
resonator, flutter or reverb treatment. These are assistant choices for listening.

Run `renders/interlude-tape-v12-j3t2ykiy/`, filename prefix
`haunted-two-step-tape-v12-`:

- `reverse-room.wav`: bars21–28. A rising reverse print of incoming dub music
  replaces23–24 while the drums pull back to60%; accepted dub returns at25.
- `warp-fold.wav`: bars45–52. During47–48, one reversed outgoing bar leads to
  half a bar forward and half a bar backward from the incoming warp. Existing
  drums recede, then the accepted warp returns at49.
- Matching `-reference.wav`, `-before-after.wav`, `-tape-solo.wav` and `-bed.wav`
  files retained. Each pass is14.545s with a20ms entry/200ms editorial exit fade;
  A/B pairs have0.8s between passes. The interlude begins3.636s into each pass,
  handing off at7.273s. Comparison gains: reverse-room +0.08467dB, warp-fold
  −0.00094dB; references0dB. Whole-passage RMS matched; no ceiling attenuation.

One native six-channel compile/render,4 tape nodes and5 buffer loads/frees
verified.10 delivered stereo48k float WAVs checked for duration, finite non-silent
audio, headroom and zero endpoints. In-context peaks −3.50/−4.14dBFS. Stored
reference/bed playback exact; changes bounded to the two-bar edits before gain
matching.42 frozen/current input hashes,5 generated sources, edit/handoff sample
continuity and accepted score/arrangement/master identity rechecked. See
`verification.json`, `input-manifest.json` and `delivery-check.json` in the run.
No main-score integration, full-song render or live lifecycle test in this pass.

Plan/results: `docs/interlude-tape-v12-plan.md`, `docs/interlude-tape-v12.json`.
Source prints/credits: `samples/interlude-tape-v12/`; these include private drum
room spill and remain local/ignored. V9 remains the accepted GitHub checkpoint.
V10 quality and V11 harp direction remain rejected. Listening question: do these
full stereo edits feel more connected and substantial? Subsequent feedback
accepts warp-fold and asks for less of a drop into dub; see V13 above.

## Context boundary — this track's own direction

User explicitly rejects the harp: “harp definitely does not fit here,” and
flags possible bleed from the Orca chat. The assistant did borrow the harp
source from separate Lattice Bloom work and let that availability steer this
song; this was an artistic-context error. Decision
`5343e4cec0764acd9a7f425470564fa5`, source
`chat:2026-11-14-harp-rejected-cross-chat-context-contamination`.

Accepted V9/GitHub checkpoint remains the baseline; main entry/arrangement
still match it. V10's source/effect quality remains rejected and V11 harp
direction is rejected. Neither is integrated. Harp source/diagnostic files
remain as historical local alternatives; their temporary audio Git exception
has been removed. V12 now auditions the existing song prints; no replacement
instrument has been selected.

Future musical decisions must be grounded in this chat, Haunted Two-Step and
KOL-44. Another track's chosen instrument/Orca plan is not evidence of a
preference here. Shared engine availability can inform implementation only
after a musical reason from this song exists. Keep the haunted/psychedelic
references, accepted notes/groove/mix and compact arc as the authority.

## Rejected direction — recorded-harp interlude V11

User says V10's idea is there, but the samples/effects are too low quality; in
clarification explicitly answers **Both** (sources and grainy/warbly effects).
Quality rejected, decision`a405503366de4360a3b48b8c146ef983`, source
`chat:2026-11-14-v10-idea-there-both-sources-and-processing-low-quality`.
Keep accepted V9 and its GitHub checkpoint; no V10 scene is integrated.

V11 rebuilds only the fairground slot31–32 in the same29–36 context. It uses
four unmodified stereo VSCO2CE harp recordings already present in the project,
CC0/pinned440300901dfe9275fd84e0b7763af1f8443ae62e. Seven notes follow the
fugue subject compressed into2bars, octave up so playback stays within about
2semitones of the measured recorded roots. Original stereo, relative source
levels and natural3.9–6.6s sample tails retained. No new plugin/library version.

Run `renders/interlude-quality-v11-587vtup5/`, prefix
`haunted-two-step-interlude-quality-v11-`:

- `natural.wav`:15.545s, real recorded phrase over the fixed original ducked bed.
- `ghosted.wav`:same source/notes, short0.75s/12ms room and quiet reversed string
  breath into the landing. Room−18dB/reverse−20dB RMS relative to direct harp.
- Both enter3.636s/land7.273s, same20ms entry/150ms bed exit plus1s release.
  Natural/ghosted playback−0.1530/−0.1532dB; old reference−0.1410dB. All complete
  contexts match RMS0.07297954. No ceiling attenuation. New peak−4.94dBFS.
- `natural-vs-ghosted.wav`, `old-vs-rebuilt.wav`:new pass16.345s; old/new control,
  direct strings, treated strings, room, reverse and fixed-bed stems retained.

One native10-channel export/render,7 actual measured-root sampled notes and6
buffer frees checked. Old reference/bed sample-identical; additive stems, room/
reverse ratios, matching levels, four byte-identical44.1kHz stereo PCM16 source
files, all note tails fitting the render and10 finite48k stereo outputs with
headroom/quiet endings verified.49 frozen input hashes rechecked;48 current
inputs match. One unrelated optional After renderer changed concurrently after
the take; it is outside this studio/devShell and its frozen copy remains intact.
First yxmxba0a pass's source-identity check compared float64 edits to float32
stored input; actual native playback was exact. Reloading stored inputs fixes
the check; final source/evidence belongs to587vtup5. Diagnostics retained.

Sources/plan/results: `sketches/interlude-harp-v11.scd`,
`sketches/render-interlude-quality-v11.py`, `docs/interlude-quality-v11-plan.md/json`.
Required original samples/license/map/credits in `samples/interlude-harp-v11/`
remain as ignored historical material; the temporary Git exception was removed
after rejection. Existing Nix source pin reused; shared
Lattice files untouched. No main-score integration/live test, and no claim that
sample metadata establishes musical quality. The harp source direction was
subsequently rejected; neither version is a candidate for integration.

## Previous audition — three interlude scenes; sound quality rejected

User on V9: “I really dig this.” Requests saving the current code to GitHub and
trying interlude-style transitions inspired by psychedelic rock/folk and Olivia
Tremor Control. V9 is now the accepted full-song checkpoint, decision
`1123b6a2aa05417f8b9a702d3b4a4eb5`, source
`chat:2026-11-14-v9-really-dig-save-github-try-interludes`.

**Saved before new music edits:** [V9 source checkpoint ff7abf6](https://github.com/dr-neptune/supercollider-projects/commit/ff7abf64a5e775b06c34224e45c20aff271887fe),
branch `codex/haunted-two-step-v9-checkpoint-20261114`.86 source/note/document
files, remote SHA verified; media/private sources remain local. The isolated
index/branch preserved the shared main checkout and unrelated local commits.
Accepted runtime pins are frozen on that branch. Receipt and source hashes:
`docs/github-v9-checkpoint*.json`.

The band's own [Black Foliage notes](https://oliviatremorcontrol.bandcamp.com/album/black-foliage-animation-music-vol-1)
describe reshaping song fragments into related electronic miniatures. V10 tries
that connection using this track's stems and an existing CC0 latch, keeping
96bars and the accepted V9 score/master intact. No artist recording sampled.
Assistant choices below await listening; no main-score integration yet.

Final run `renders/interludes-v10-ccgc2iwx/`, with filename prefix
`haunted-two-step-interludes-v10-`:

- `reverse-postcard.wav`:14.545s, bars21–28. A backwards octave-up subject grows
  into a little room during23–24, then lands in the dub section25.
- `pocket-fairground.wav`:14.545s, bars29–36. During31–32, slosh excites tuned
  F#minor7 resonators, with octave-related subject grains and quiet latch clicks;
  development33 arrives as the room opens.
- `tape-trapdoor.wav`:14.545s, bars45–52. During47–48, the kit slows/darkens,
  a reversed subject halo hangs behind it, then the accepted warp49 arrives.
- In each preview the scene starts3.636s and the handoff7.273s.20ms entry and
  150ms edited exit. Candidate playback compensation+0.376/−0.141/+0.503dB;
  each reference0dB. Separate matched references and before/after files retained.
- `three-scenes.wav`:45.236s montage; scenes' passages start0/15.345/30.691s.
- `full-alternative.wav`:185.135s, all three in context. Original reference,
  ducked bed and scene-only stems retained, no common ceiling attenuation.

One native10-channel render/export. Actual three nodes/scene times, six buffer
loads/frees, reference sample identity, bounded windows/releases, source/return
levels and45 frozen/current input hashes checked. Independent delivery checks
verify14 stereo48k finite non-silent WAVs, additive stems, matched previews,
headroom/clean full ending and unchanged checkpoint score/note/master. Full
alternative peak−3.184dBFS. First qlpe1miw pass rendered but timing checks
caught control-block-early scene output; OffsetOut corrected sample placement.
Failed raw/source/logs preserved; final evidence belongs to ccgc2iwx.

Sources/plan/results: `sketches/interlude-scenes-v10.scd`,
`sketches/render-interludes-v10.py`, `docs/interludes-v10-plan.md/json`.
Generated short snippets and credits remain locally under
`samples/interludes-v10/` and frozen in run. Native existing UGens only; no
new engine/library, runtime-framework change, live test or musical acceptance
of these scenes is claimed. Listening question: which interludes should we keep?

## Accepted full song — compact V9 checkpoint

User approved the compact form and instructed “Let's make it happen,” decision
`c925da4387464fd7895a2fe47ac0baf9`, source
`chat:2026-11-14-compact96-form-approved-build`. The first realization now uses
the accepted notes, dirty/slosh groove and V8 ghostly blend throughout. User
subsequently accepted this realization (“I really dig this”); it is the saved
baseline for the interlude auditions above.

Final run `renders/compact-song-v9-_5b9ix4g/`:

- `haunted-two-step-compact-v9-full.wav`:185.135s/3:05, stereo48kfloat master.
- `haunted-two-step-compact-v9-full.mp3`:3.1MB listening copy, decoded/checked.
- `haunted-two-step-compact-v9-warp-return.wav`:58.182s actual-master bars45–76;
  warp7.273s, return36.364s.20ms edited entry/150ms exit; inherited FX state,
  not a fresh render or a natural ending. Interior is sample-identical.
- Drum, direct-fugue, shared-room, Rainbow, shaker and core stems retained.

| Bars | Section | Start in full song |
| --- | --- | --- |
| 1–8 | Arrival |0:00 |
| 9–24 | First groove |0:15 |
| 25–32 | Dub exchange |0:44 |
| 33–48 | Development |0:59 |
| 49–64 | Psychedelic warp |1:28 |
| 65–88 | Return |1:57 |
| 89–96 | Dissolve |2:40 |

The fugue source blocks create473 actual guide events; all158 original notes
play intact across the final return/outro, including held notes across bar89
and the complete cadence. Two held notes shorten at the earlier dub edit;
original JSON/SC/MIDI/XML remain unchanged. Existing compiled guide/wear engines
are byte-identical. Reuse accepted8-bar rhythm recordings as loops with6ms seam
shaping80ms before the downbeat, rotated4bars to match source phrase placement;
attacks are outside the seam edits. The original slosh performance is retained,
not a newly simulated whole-song particle state. Main kit runs half-speed for
16warp bars while shaker stays at132; musical-rate cues keep them anchored.
Darkening/lowered pitch, rising echoes, gradual escape, a brief fakeout and
one surviving bent echo shape the contrast. Room/Rainbow run continuously.

Final three native renders/two score exports, exact96-bar form and29 control
cues,473 actual note timings/pitches/durations/routes/levels,16 original compiled
definitions, full final158 notes, three buffers' allocation/free, all50 frozen
input hashes, additive stems and eight WAV outputs checked. MP3 decoded and
verified finite/unclipped. Master peak−3.18dBFS; final half-second~4e−10 peak.
One+0.0113dB master gain matches the corresponding accepted V8 return window;
no peak-ceiling attenuation required. Custom full-song artifact/integration
checks are in `checks/integration.json`; no unsupported studio tier/live test
is claimed.

Fresh review caught an80ms half-speed phase lag; the actual-score regression
failed on the old take, then the corrected final run passed score and rendered
attack checks (warp bars49/57~4.98/6.48ms, return65~2.30ms after downbeat, with
original loose source intact). Review/fix evidence is in
`docs/compact-song-v9-review.md` and `compact-song-v9-execution.md`. First MP3
PATH failure and pre-correction take are retained; no old checks are attributed
to this final source. Technical checks establish behavior, not musical fit.

Offline entry: `score.scd`/`parts/compact-song-v9.scd`; full preparation/render
is `sketches/render-compact-song-v9.py`; independent checker is adjacent.
Approved design/plan and current results are `docs/compact-song-v9-*` and
`docs/compact-song-v9.json`. Prepared rhythm sources/credits are retained in
`samples/compact-v9/` and frozen in the run; restricted derivatives stay local
and ignored. No new engine/sample acquisition, runtime or Emacs change. The
later source checkpoint is linked above; previous drafts and passes remain intact.

Listening response: “I really dig this”; save V9 and try local interlude scenes.

## Previous stage — whole-song structure discussion

On November14 the user answered V8 “yes, much better” and asked what the whole
song has and how to make it more exciting/fun. This accepts the eight-bar
ghostly blend/lower-fugue direction as the current basis, not a newly integrated
whole song or every earlier independent phrasing/balance proposal. Decision
`ea52f7b362a1430eb0a295c6a5c78939`, source
`chat:2026-11-14-v8-much-better-whole-song-excitement`.

Existing material: accepted dirty/slosh groove and V8 eight-bar blend; accepted
32-bar/158-note F#minor fugue (subject/answer, inversion, overlapping entries,
half-speed bass, prepared ending). Older full draft is128bars at132BPM, sections
8intro/24refrain/16open/24developed/16warp/24final/16coda. Its earlier melody was
rejected; it predates the fugue/current drums. V8 has not been integrated into
that score. The agreed sudden16-bar psychedelic warp/gradual escape before the
final return remains the emotional direction.

Current assistant recommendation for discussion: compact96bars (~2:55 active,
about3:05 with release):8arrival/16first groove/8dub exchange/16development/
16warp/24return/8dissolve. Tease the subject early, let the existing voices trade
foreground with the drums, reserve all-three-voice density for peaks and use a
few clear dropouts/echo surprises. Alternative: retain the longer, more gradual
128-bar arc. These structure choices are proposals, not user-approved changes;
no score/audio rebuild has been performed. Next: choose the arc, then audition
the warp/return with the accepted sound before full integration.

## Accepted blend audition — ghostly space around the fugue

The user still hears the fugue as separate from the drums and proposes a little
reverb, about1dB lower and Rainbow Machine delay. V8 uses the existing native
Rainbow-inspired primary/octave feedback character and HTS V4's dark3.1s room.
The direct V7 drum stem, groove, notes, slosh and basic fugue sound stay fixed;
V7's exact body/balance remains unaccepted. New effects start from rest at this
excerpt. A small0.04 drum send shares the new room; direct drums are untouched.

In `renders/fugue-ghost-v8-n22pc70o/`:

- `haunted-two-step-fugue-ghost-v8-mix.wav`:25.135s, fugue bars5–12 with3s extra
  release; entry0.35s, lower voice7.623s. Listen into the ending for the trails.
- `haunted-two-step-fugue-ghost-v8-before-after.wav`:51.071s, V7 first, new
  pass25.935s/music26.285s. Active average levels matched: candidate+0.2994dB,
  reference0dB, no ceiling attenuation.
- Direct fugue, shared room, Rainbow, combined fugue/effects, new effects and
  drums stems retained. `...-minus1db-control.wav` and
  `...-minus1db-vs-ghost.wav` preserve the fader-only control (match+0.2998dB).

Combined fugue plus added effects is exactly1dB lower in active RMS than V7
before uniform comparison gain. Direct-only bus fader−1.0381dB; new room−17dB
and Rainbow−19dB RMS relative to direct fugue. The room contains a small drum
send and is not labelled an isolated fugue-only return. Delay times adapt the
existing network to132BPM, with small detuning, octave-up shadow and phrase-end
feedback blooms. No hardware pedal emulation or new source/plugin claimed.
The user subsequently accepted the improved blend direction on this passage;
whole-song behavior remains to be auditioned after the form is chosen.

One pinned native export/10-channel offline render completed. Exact original
reference/drum/fugue identities before faders, accepted note/model hashes,
actual node/buffer controls, additive stems, prescribed bus/return ratios,
matching levels and frozen/output hashes checked. Eleven stereo48kHz finite
non-silent files have expected duration, headroom (new mix−3.36dBFS) and quiet
endings. New return peak in the second before the final fade is~0.000000986;
last0.6s fade/0.2s zero hold affect only new wet returns. No full-song/live
integration. Source/plan/results: `sketches/fugue-ghost-v8.scd`,
`sketches/render-fugue-ghost-v8.py`, `docs/fugue-ghost-v8-plan.md/json`.

Listening response: “yes, much better”; move to whole-song structure discussion.

## Previous audition — fuller, more forward drums

V6 “feels better,” but the user still hears the fugue at10 versus drums/shaker
at7, and suggests thicker drums. V7 keeps the fugue, groove and accepted slosh
motion. Assistant choices: kit+4dB, another+6dB on the shaker, plus a warm
parallel body under the existing non-shaker attacks. The shaker bypasses that
processor. Band85–2400Hz, linked compression0.035/0.28/12ms/160ms,
tanh drive5, makeup2.8 and blend0.65; full settings in the plan/results.

In `renders/drum-body-v7-w0h995fa/`:

- `haunted-two-step-drum-body-v7-mix.wav`:22.135s, same fugue bars5–12;
  entry0.35s/lower voice7.623s.
- `haunted-two-step-drum-body-v7-before-after.wav`:45.071s; V6 first, new
  pass22.935s/music23.285s. Active average playback level matched; new−3.259dB
  uniform comparison gain, reference0dB. Relative balance change is retained.
- Fixed music, dry core, shaker, parallel body and complete drum stems retained.
- `haunted-two-step-drum-body-v7-gain-only-control.wav` and
  `...-gain-only-vs-body.wav` retain the otherwise identical forward-fader
  condition without the body return; gain-only comparison gain−1.712dB.

Before uniform playback gain, drum/fugue RMS changes from−3.363 to+3.208dB;
gain-only control+0.668dB. Body-band RMS rises7.134dB (3.875dB at matched mix
playback). Drum crest changes only16.38→16.30dB: no large crest/dynamic reduction
is claimed. Parallel return RMS is5.58dB below the dry core. These are measured
changes, not musical acceptance. New mix peak−3.34dBFS, no ceiling attenuation.

One pinned native score export/16-channel render completed. Exact reference and
fugue identity before comparison gain; dry-core/shaker prescribed gains, additive
stems, actual native controls and buffer cleanup, accepted note/model hashes,
source snapshots and10 finite non-silent stereo48kHz files/durations/headroom/
quiet endings checked. Existing processed samples only; no new engine/source,
note/timing/reverb rewrite, full-song integration or live lifecycle claim.
Source `sketches/drum-body-v7.scd`, `sketches/render-drum-body-v7.py`; plan/results
`docs/drum-body-v7-plan.md/json`. Exact settings/balance await listening.

Listening response: the fugue still feels unmixed with the drums; try ghostly
space, a little reverb, about1dB down and Rainbow delay on the fugue. No musical
acceptance of V7's exact drum body/level is inferred.

## Previous audition — shaker level against the fugue

User accepted the continuous slosh motion (“It does!”) and asked to bring the
shaker up against the fugue. This eight-bar pass raises only its processed
contribution by **8 dB**; the motion, accents, pattern and other parts stay fixed.
The user found this better, but requested still more drum/shaker prominence and
possibly thicker drums. This exact balance was not accepted; V7 follows above.

In `renders/shaker-level-v6-_4420r_o/`:

- `haunted-two-step-shaker-level-v6-mix.wav`:22.135s, fugue bars5–12 with the
  louder shaker; music begins0.35s, lower voice enters7.623s.
- `haunted-two-step-shaker-level-v6-before-after.wav`:45.071s, previous level
  first; new pass22.935s/music23.285s. Active average levels matched; candidate
  compensation−0.00278dB, reference0dB, no common attenuation required.
- Reference, shaker contribution, fixed background and fugue stems retained.

The processed contribution is the difference between the accepted recording
and a new source-removed render through the same shared drum colour. It includes
small nonlinear interactions attributable to the shaker. Its post-colour fader
preserves the previously heard background rather than changing bus saturation.
Actual measured change7.99999975dB. Background and fugue are sample-identical
before comparison gain; all60 sampled hits and accepted motion/excitation/note
sources preserved. Three native renders/two score exports, gain routing, buffer
cleanup, additive stems, hashes and six stereo48kHz files checked. Peak−5.59dBFS,
quiet endings. Scope is a short offline level audition. Evidence and frozen
sources remain in the run and `docs/shaker-level-v6.json`; plan and renderer
are `docs/shaker-level-v6-plan.md`, `sketches/render-shaker-level-v6.py`.

Listening response: improved, still too far back against the fugue.

## Accepted motion audition — continuous slosh shaker

User likes the shaker role/pattern but says it does not move like a real shaker,
and asks for a sloshier algorithm. The new source models continuous motion:
40 virtual grains lag inside a moving cavity, make asynchronous endcap catches,
and excite small contact clouds plus a decaying residual rattle. State carries
across all192 strokes of a12-bar simulation, including four-bar lead-in. The
existing128-stroke target pattern/accents/swing remain the gestural clock.

In `renders/slosh-shaker-v5-z56r3rd4/`:

- `haunted-two-step-slosh-v5-mix.wav`:22.135s, same fugue bars5–12 with the new
  shaker. Original fugue phrasing is held fixed; earlier relaxed-vs-original
  preference is still undecided. Lower entry~7.62s.
- `haunted-two-step-slosh-v5-shaker-alone-before-after.wav`:17.245s edited solo
  comparison, old first/new9.023s. Both raised about23.3dB for hearing detail;
  four-bar excerpts have80ms exit fades and0.6s silence.
- `haunted-two-step-slosh-v5-context-before-after.wav`:45.071s matched context,
  old reset-burst reference then new continuous model22.935s/music23.285s.
- Reference, drum and fixed-music stems retained.

`sketches/slosh-shaker-model-v5.py` exposes grain count/cavity/travel, drag,
bounce,70ms reservoir and18ms catch scatter. Every catch excites seven smaller
contacts. Native `slosh-shaker-v5.scd` supplies broad shell modes; renderer is
adjacent. This original physically informed1D/statistical approximation is not
a calibrated full granular simulation; no STK code or new engine/sample added.

Final render has6998 resolved collisions. Median10–90% stroke-energy span is
79.29ms versus old14.38ms, and late-third energy13.11% versus1.27%. These confirm
broader source motion, not musical/realism acceptance. Five behavioral checks
cover stillness, bounds, deterministic variation, carry/settling and contact
dispersion. Seven pinned native renders/three exports, actual192old/1continuous
shaker instances, common60 sampled hits/24kick returns and matching buffer
lifecycles checked. Same fugue audio and accepted note files; additive stems,
source/output hashes and finite/non-silent48kHz stereo duration/headroom/quiet
endings verified. New mix peak−5.63dBFS. Whole-mix gains−.00615/−.00639dB
(difference<.001dB); shaker-source calibration−16.921dB, common drum+.148dB.
No full-song/live/runtime/guitar-source claim. Details, intermediates and limits
in `docs/slosh-shaker-v5-plan.md/json` and the frozen run.

User subsequently accepted the rolling motion; only its level against the fugue
is reopened in V6 above. Earlier original-vs-relaxed fugue phrasing remains open.

## Previous audition — common shaker pulse and breathing fugue

The user likes the fugue sound but finds the drums disconnected; asks whether
the formal fugue can loosen and whether a minipops-inspired shaker could anchor
the groove. Current notes/sound/balance are the basis. New rhythm/performance
choices below are assistant auditions, awaiting listening.

In `renders/shared-pulse-v4-odwpmhwi/`:

- `haunted-two-step-shaker-v4-original-phrasing.wav`:22.135s, same fugue music
  as V3 over new simpler drums and a quiet original shaker.
- `haunted-two-step-shaker-v4-relaxed-phrasing.wav`:same passage/drums, with
  phrase-shaped note arrival/weight changes. Lower voice enters around7.63s.
- `haunted-two-step-shaker-v4-phrasing-comparison.wav`:45.071s; original
  performance first, relaxed version22.935s/music23.285s. Both have new drums.
- `haunted-two-step-shaker-v4-drums-comparison.wav`:previous V3 first, new
  shaker/skeleton with unchanged fugue performance second. Same cue timings.
- New drum and relaxed-music stems at candidate mix gain.

Drums retain16 kick/16 snare/8 clap layers at existing times; snare−2dB, clap
−8dB. Hats/break/object/ghost details removed. The procedural noise/rattle
shaker has128 quiet16ths,57% nominal swing, stable quarter anchors and a repeating
accent pattern. It uses the same native drum room/worn medium; original V5 kick
body/seeds/tails retained. No reference-song recording or new sample acquisition.

The relaxed fugue preserves written pitches/order/durations/registers and native
tone/effect definitions, varying actual arrivals−6…+30ms and amplitudes.90–1.04
along deliberate16-beat curves. Four earlier bars fill effects;40ms allows
delayed releases. The notation/MIDI remain unchanged. Original performance music
and common new drums null against their source after removing comparison gains.

All active average levels matched. Whole-mix gains: original phrasing+0.005dB,
relaxed+0.015dB (relative+.010dB). Additional level calibration: performed music
+0.180dB, new drums+0.165dB to retain the prior music/drum energy relationship.
Four pinned native offline renders plus three language exports completed.
Actual53-note prefix/40 retained drum/128shaker events, exact preserved controls,
source/SynthDef hashes, engine identity, note order, additive stems and48kHz
stereo/duration/finite/headroom/quiet-ending checks completed. Both new peaks
below−5.29dBFS. No full-song/live-runtime/new-guitar claim. Exact inputs/audio/
logs/checks and settings are retained in the run and `docs/shared-pulse-v4.*`.

**Listening question:** does the original or relaxed phrasing sit better over
the common shaker pulse?

## Previous audition — pull the melody behind the beat

The user said the effects help but the mix remains off, then clarified:
**“Melody too loud or upfront.”** The accepted fugue notes and useful effect
character are preserved. V2's active music RMS was11.06dB above its drum stem;
this measured imbalance supports that listening response, rather than defining
a universal mixing target.

`renders/fugue-balance-v3-jac47z1p/` contains:

- `haunted-two-step-fugue-balance-v3-mix.wav`: same22.095s bars5–12/350ms lead-in/
  7.2s release. Direct melody−8dB and wet return−5dB against unchanged drum fader.
- `haunted-two-step-fugue-balance-v3-before-after.wav`:44.991s; previous V2 first,
  revised balance22.895s/music23.245s. Matched active RMS; candidate whole-mix
  compensation+6.366dB relative to V2 delivery applies equally to every stem.
- Same-gain drums, music and wet return; separate previous-version reference.

Exact recorded V2 tone/room/delay/chorus/panning/timing retained: this pass changes
two static faders. Wet is3dB higher relative to direct sound, moving the line
back without adding effects. Music/drum RMS ratio decreases11.06→3.37dB
(−7.69dB). Final whole-mix level matching preserves that changed ratio; the−8dB
move describes the melody against drums, not an absolute playback-level claim.

Pinned native gain-only compile/10-channel render completed. Previous reference
and dry drums are sample-identical before matching; expected body/wet gain
ratios, additive stems, unchanged accepted score/MIDI/XML hashes, source time,
buffer lifecycle and frozen hashes checked. Six stereo48kfloat outputs have
expected durations, finite/non-silent samples, headroom (new mix−4.71dBFS) and
quiet endings. No note rewrite, new engine/source/EQ/room/dynamics or full-song/
live-runtime change. Details: `docs/fugue-balance-v3-plan.md/json`.

**Listening question:** is the melody sitting far enough back in the beat now?

## Previous audition — shared space around the accepted fugue

User: “the notes themselves are great!” The158-note fugue composition is now
accepted. The next request concerns engine/tone/effects so the music blends
better. This short audition processes the exact accepted recording; no notes,
registers, musical timing, form or dry drum attacks were rewritten.

`renders/fugue-blend-v2-o5rpskjz/` contains:

- `haunted-two-step-fugue-blend-v2-mix.wav`:22.095s, bars5–12 with350ms lead-in
  and7.2s release; lower voice enters7.623s. The effect has four earlier bars of
  actual material to establish its room/delay state.
- `haunted-two-step-fugue-blend-v2-before-after.wav`:44.991s, original first,
  treatment starts22.895s/music23.245s. Active RMS matched; candidate+0.330dB
  relative compensation, with the same candidate gain on its stems.
- Same-gain drums, processed music and wet return; reference retained separately.

Assistant settings: gentle soft saturation/−1.8dB at1050Hz, restrained13/19ms
stereo motion and short early reflections, dark dotted-eighth/quarter echoes,
shared3s JPverb room with24ms predelay and a return reduced during active music.
This keeps the existing native engine. It is an effects-first blend test;
recorded EBow guitar/source authenticity and a new engine remain untested.

Source recording reconstructs the accepted full master before this edit. Both
passes use identical source ending with a2ms edit and zero input afterward, so
the7.2s tail contains no later episode notes. Actual reference playback and dry
drum null errors are zero before level compensation. Candidate/drum/body/wet
sum checked. Existing158-note score/MIDI/XML hashes match the accepted revision;
46 notes begin within the selected eight bars. Pinned offline compile/10-channel
render completed. Delivered stereo48kfloat outputs are finite/non-silent,
correctly timed, have headroom (candidate−7.49dBFS), and quiet endings. The first
added release second RMS is.00863 at mix gain. Full frozen inputs/logs/settings
and verification remain in the run and `docs/fugue-blend-v2.json`; scope is short
offline audition, not live-runtime or full-song integration. No new acquisition.

**Listening question:** do the voices share the drums' space while staying clear?

## Accepted composition — three-voice fugue; sound under development

The user chose EBow-style guitar, then asked to compose an interesting fugue
fitting the track before developing that sound. This separate32-bar/132BPM
composition uses sustained lines and the existing sparse groove. The notes were
subsequently accepted; its guide tone/blend remain under development. It has not
replaced the full song.

`renders/fugue-v1-gglwnia3/` contains the final158-note composition guide:

- `haunted-two-step-fugue-v1-in-context.wav`:65.732s with release; plain guide
  voices over the retained sparse drums and existing worn music processing.
- `haunted-two-step-fugue-v1-sustained-guide.wav`: the same writing dry, without
  drums or wear; same gain as the other files, intentionally quieter.
- `haunted-two-step-fugue-v1-exposition-bars05-12.wav`:15.045s actual-context
  excerpt, upper answer then lower subject at7.273s; edited0.7s exit fade and
  0.5s silence. Individual dry upper/middle/lower guides and drum stem retained.

The four-bar subject F#–C#–B–A–C#–E–F# has long arrivals and a folded-down ending.
Middle entry0.35s, upper fifth-up answer7.623s, lower tonic entry14.895s. The
countersubject recurs in exchanged register. A descending episode starts22.168s;
scale inversion29.441s; overlapping entries and half-speed subject bass36.714s
(second overlapping entry40.350s). A prepared4–3 suspension leads into the quiet
F# minor cadence51.259–58.532s. The three lines supply the harmony; the former
pad and separate root-bass pattern are not layered into this sketch.

Harmony follows the contrapuntal writing through F# minor, D/A/E regions and
C# dominant colour, with intentional ninth/seventh pedal colours. The exact
notes/form are assistant composition choices. Guide uses the existing round
voice's native sine/second-harmonic core with sustained note envelopes. EBow
source acquisition, guitar timbre and sound acceptance are deferred.

Score files: `parts/fugue-v1.musicxml`, `parts/fugue-v1.mid`, editable note/form
data in `parts/fugue-v1.json`; composition/render helpers beside the guide
sketch. Actual OSC matches all158 notes; MIDI/XML round-trips match the source.
Audits cover exact entries/augmentation, scale inversion, recurring counterline,
monophonic parts, no crossings or parallel perfect fifths/octaves at sounding
note changes, prepared ending, rendered onsets, source/score hashes and audio
duration/channels/finite samples/headroom/quiet endings/stem consistency.
One−4.301dB delivery gain applies to every file; drums−5.143dB relative to their
V2 score level. Context peak−7.75dBFS. These are offline composition/audition
checks, not a strict-species certificate, musical acceptance, full-song
integration or live-runtime result. Details: `docs/fugue-v1-plan.md/json`.

**Listening question:** does the interplay feel hypnotic, or too formal for the
track?

## Previous audition — cohesive arpeggio and more space

The user's response to full V1 was that the melody felt misaligned, followed by
a request for a more theoretically grounded arpeggio/progression and more space
in the beat. Full V1 is retained as the earlier composition draft. The accepted
dirty palette and loose timing remain the basis for this new eight-bar test.

In `renders/cohesion-v2-9jb9q948/`:

- `haunted-two-step-cohesion-v2-mix.wav`: new eight-bar version,22.096s including
  release. Music starts0.35s; chords change3.986/7.623/11.259s.
- `haunted-two-step-cohesion-v2-before-after.wav`: original full-V1 bars9–16
  first, new pass starts22.896s/music23.246s. Active RMS matched; candidate
  +1.807dB/reference+.475dB from raw, a relative+1.332dB candidate adjustment.
- Same-gain drum and pitched/FX diagnostic files. The latter includes the whole
  dub return, including selected drum echoes; it is not a pure melody solo.

Assistant choices: F#m7 → Dmaj7 → Amaj7 → E(add9), two bars each, with a repeating
chord-tone arpeggio. Each bar's first melody note anchors to the beat; off-beat
notes hang back slightly. Existing percussion decreases175→80 events and bass
32→12. All retained drum times/amplitudes/sample controls and selected V5 kick
treatment settings are unchanged. Same23ms melodic attack, shorter120ms release,
less wet send, pad dry releases complete before changes, and one dotted-eighth
reflection with a shorter room in place of recirculating melody echoes.

Pinned native compilation/rendering completed for sparse original drums, V2
wear, selected V5 kick return, new mix and original refrain control. Actual OSC
checks cover selected-event identity, chord pitch classes, downbeat anchors,
pad endings and13 buffer loads/frees. Stereo48kfloat audio has expected lengths,
finite non-silent samples, headroom (new mix−1.87dBFS), quiet endings and matching
stems. Both passages initialize effects afresh; this is an offline audition,
not a master-excerpt identity, full-song integration or live-runtime claim.

Sources/settings/checks are in `docs/cohesion-eight-bars-v2.md` and adjacent JSON;
`sketches/render-cohesion-v2.py` retains frozen inputs, actual OSC and logs in
the generated run. No new engine/sample acquisition. Restricted drum source
derivatives remain local/ignored. This musical revision awaits listening.

**Listening question:** does the arpeggio feel joined to the groove while keeping
its loose, haunted character?

## Earlier composition draft — full song V1

The user approved proceeding with the sudden-entry/gradual-escape psychedelic
contrast. The first complete draft develops the accepted palette into a
**128-bar /132BPM /4:00.277** song with a complete melodic refrain, a brighter
open passage, a chromatic half-time warp and a final return/coda. Exact new
notes, voicings and arrangement balances are assistant composition choices for
listening; its melodic cohesion was subsequently rejected as described above.
Title/album placement open.

In `renders/full-song-v1-eiq3iaj9/`:

- `haunted-two-step-full-song-v1.mp3`: complete listening copy.
- `haunted-two-step-full-song-v1.wav`: stereo48kfloat full master.
- `haunted-two-step-refrain-warp-return-v1.wav`: actual-master bars65–96,
  58.682s with an edited1.5s exit fade and0.5s silence. **Warp at14.55s; full
  shuffle returns43.64s.** It preserves the master's inherited delay/reverb.

| Full time | Bars | Passage |
| --- | --- | --- |
| 0:00–0:15 | 1–8 | Motif fragments and gathering shuffle. |
| 0:15–0:59 | 9–32 | Complete question/answer refrain, developed across three waves. |
| 0:59–1:28 | 33–48 | A-major-centred long-note opening with much less percussion. |
| 1:28–2:11 | 49–72 | Reharmonized refrain and quieter answering voices. |
| 2:11–2:40 | 73–88 | Sudden narrow half-time warp; high/low speakers and chromatic bass/chords; last four bars restore the contour. |
| 2:40–3:24 | 89–112 | Full shuffle and complete refrain return. |
| 3:24–4:00 | 113–128 + release | Melodic coda, thinning pulse and final afterimage. |

The accepted drums/kick are retained as a separately prepared recording without
old pitched backing (`samples/full-draft-source-v1.json`). New music uses the
same native bass/vowel/chord voices and existing waveforms, with selective dub
sends and retained worn processing techniques. Main F# minor harmony opens into
relative-major colour; the warp shifts F#m9/Fmaj9/Bbmaj7#11 beneath E anchors.

The earlier listening question concerned whether the warped detour made the
complete melody's return land. The latest response instead prioritizes melodic
cohesion and density; warp/form acceptance is not inferred from it.

The offline entry is `sketches/full-song-v1.scd`; it loads
`parts/full-draft-voices-v1.scd` and `parts/full-draft-form-v1.scd`.
`HTS_FULL_OSC` exports the score and `HTS_FULL_EVENTS` its event trace. The
retained standalone passage uses `HTS_FULL_START_BAR=65 HTS_FULL_BARS=32` but has
fresh initial effect state, so it is a diagnostic rather than the delivered
actual-master excerpt. Render four channels with the pinned launcher/runtime,
`scsynth -m 65536 -N ... 48000 WAV float -i 0 -o 4 -D 0`.

Actual export/render checks cover1113 musical notes,345 lead events,13 matching
buffer allocations/frees, section placement, kick withdrawal/open-section
contrast, warp entry/escape/return and sample/channel identities. Both raw
renders and delivered stereo files are finite, non-silent, correctly timed and
end quietly. One common+0.469dB gain matches the first refrain to the accepted
reference; master peak−1.48dBFS. MP3 was decoded and checked. These are native
offline composition/integration checks, not live/Emacs/runtime-tier results.

Source/runtime/sample snapshots, actual OSC/events, raw, logs, packaging source
and verification stay in the generated run. `docs/full-song-v1.json` holds the
compact result; `docs/full-song-v1-review.md` records fresh review and the
resolved standalone-preview state finding. Earlier sketches/takes and other
tracks remain intact. No new engine/library/sample acquisition or live player
was added; restricted derivatives stay local and ignored.

## Accepted sound checkpoint — filthy kick V5

`renders/kick-v5-tp3hu_xa/` contains:

- `haunted-two-step-filthy-kick-v5-mix.wav`: new kick treatment in context,22.096s.
- `haunted-two-step-filthy-kick-v5-before-after.wav`: accepted V4 first; V5 starts
  **22.896 seconds**, first kick around **23.25 seconds**. Total44.992s.
- `haunted-two-step-filthy-kick-v5-kick-return.wav`: only the added kick body,
  noise and decay at its actual mix gain; this is not the complete kick solo.

The original recorded kick excites a driven resonant body at108/161/283Hz, scaled
by each kick's existing playback rate. A short pink-noise rasp sweeps down
through a bandpass, while a lowpass closes from1350 to330Hz. The added body
arrives8ms after each source-aligned kick, preserving the original attack.
Its envelope extends up to **0.52 seconds** and shortens toward0.22 seconds
where kicks fall close together. All26 timing positions and amplitude accents
come from the retained V3 performance. Exact resonance/drive/noise amounts and
tail lengths are assistant choices for this audition.

The complete accepted V4 recording, including all its effects, is untouched in
the dry reference. V5 adds only this kick-locked return. The candidate is
attenuated **0.615dB** for active-passage stereo RMS matching; the kick-return
diagnostic shares that gain. V4 stays at its original delivered level.

User response: “That sounds great!!” They then requested discussing song
structure, stronger contrasts and more melodic/harmonic development first.
This accepts the kick direction; it does not approve an uncomposed full form.

`sketches/filthy-kick-eight-bars-v5.scd` exports through the pinned launcher with
`HTS_KICK_OSC`, `HTS_KICK_SOURCE`, `HTS_KICK_SAMPLE`, `HTS_KICK_CUES` and optional
`HTS_KICK_TRACE`. The source is frozen V4 stereo plus the existing private kick;
the26 derived cue rows preserve actual kick timing, amplitudes and rates. The
server writes candidate, V4 reference and new kick return as six channels.

Actual native offline export/render and audition checks passed:26 exported
kick events matched their time/amp/rate/tail/seed cues; both buffers have matching
free messages; dry V4 is sample-for-sample identical; output equals dry plus
return within2.98e−8. All delivered audio is finite non-silent stereo48kfloat,
with expected lengths, headroom and quiet endings (mix **−2.28dBFS**). The first
kick has measurable added energy300–500ms after onset. These measurements do
not establish the musical balance with the bass.

The first, undelivered tail was too faint in the measured late window; its raw,
source and logs remain in `renders/kick-v5-r5rfiwrl/`. The final pass strengthens
sample excitation and resonator decay with a gentler release. Both takes are
retained. No new sample/library/plugin/engine was acquired; the existing source
credits and restricted one-shot exclusion still apply.

Exact settings, per-hit cues, source/OSC/raw/audio/log hashes and checks are in
`docs/filthy-kick-eight-bars-v5.json` and the retained run. The packager is
`sketches/package-filthy-kick-v5.py`. This remains a custom offline audition,
without a supported studio adapter or new live/full-song/runtime-tier claim.

## Previous effects pass — dub character V4 accepted

`renders/dub-v4-2olkmo8c/` contains:

- `haunted-two-step-dub-v4-mix.wav`: new effects over V3, 22.096 seconds.
- `haunted-two-step-dub-v4-before-after.wav`: V3 first; V4 starts **22.896 seconds**,
  with the groove at **23.25 seconds**. Total44.992 seconds.
- `haunted-two-step-dub-v4-effects.wav`: only the new effect return at mix gain.

The first audible echo arrives at **1.97 seconds**. Four brief windows catch
selected snare/percussion attacks in drifting, dark stereo cross-feedback
echoes. Two phrase-end windows, around7.05/14.32 seconds, feed a lower pitched,
slightly unstable bloom into a dark room. The first lower bloom follows around
7.4 seconds. The effect return ducks under drum attacks so the shuffle can stay
clear. This dub interpretation, exact gates and effect amounts are assistant
choices for listening; no new sample or engine is involved.

V3's complete dry recording is preserved sample-for-sample. Its timing,
dynamics, worn tone, bass and harmony are not regenerated. The new output is
that recording plus the separate effect return (checked within2.98e−8 sample
amplitude). The new mix is attenuated **0.063dB** to match V3's active-passage
stereo RMS; the wet diagnostic shares that gain. V3 retains its delivered gain.

User response: “this sounds great!” They requested making the kick filthier
with some noise and more decay. Retain V4's effects for that focused change.

`sketches/dub-character-eight-bars-v4.scd` exports through the pinned launcher.
Its `HTS_FX_OSC`, `HTS_FX_SOURCE`, `HTS_FX_CUES` and optional `HTS_FX_TRACE`
inputs point to distinct score, packed V3 source, derived automation and trace
paths. Render six channels: new mix, untouched V3, wet return. The run retains
source/runtime snapshots, all input stems, derived cue source/JSON, actual OSC,
raw audio, logs, packager and verification. Exact settings/checks/hashes are in
`docs/dub-character-eight-bars-v4.json`; `package-dub-v4.py` verifies delivery.

Pinned native offline export/render passed after correcting an upper cue-time
guard's parentheses. The failed source/logs remain in `renders/dub-v4-wxu769jo/`;
it produced no audio. Delivered stereo48kfloat outputs have expected durations,
finite non-silent samples, headroom and clean endings (new mix **−2.78dBFS**).
The first1.9 seconds are exactly dry before level matching. These are offline
audition checks, with no new whole-song/live/runtime-tier claim.

## Previous groove pass — stumbling V3 retained

`renders/stumble-v3-_3mvv5q1/` contains:

- `haunted-two-step-stumble-v3-mix.wav`: new eight-bar pass, 22.096 seconds.
- `haunted-two-step-stumble-v3-before-after.wav`: worn V2 first, looser V3
  starts at **22.896 seconds**, with its first groove at **23.25 seconds**.
- `haunted-two-step-stumble-v3-drums.wav`: drums at their actual candidate gain.
- `haunted-two-step-stumble-v3-music.wav`: complementary backing diagnostic.

The same 175 sampled drum hits now use recurring pushes/drags and accent
patterns. Bar-opening kicks stay close to their old anchors; other kicks lean
forward/back, backbeats and claps hang back together, and the hats/ghost/object
lines have uneven loud/quiet inflections. The changes are repeatable musical
phrasing, with no randomized timing or newly added hits. The assistant selected
the exact timing and accent patterns for this audition.

Actual exported OSC shows **−25 to +39 ms** changes from the previous drum
placement (mean absolute change14.75ms), and amplitude multipliers **0.51–1.24**.
All other hit controls—including sample, attack/hold, rate, pan and sends—remain
unchanged. The 236 total musical events, SynthDefs and non-drum event parameters
are preserved. The rendered drums are paired with the frozen original music,
then passed through the **unchanged V2 wear processor**. The resulting backing
is sample-for-sample identical to V2 before the final comparison gain.

The candidate receives **+2.576 dB** relative to its raw processed output to
match V2's active-passage stereo RMS: only **+0.189 dB** more than V2's gain.
Both candidate stems share that compensation. The original V2 reference is its
unchanged delivered audio. This controls measured level, not perceived loudness.

User response: “That does sound better!” They requested effects atop it for a
more pronounced character. V3's groove is retained for the effects audition;
this does not establish whole-song acceptance.

Sources: `sketches/stumble-eight-bars-v3.scd`, `prepare-stumble-v3.py` and
`package-stumble-v3.py`. V3's score renders through the pinned launcher first;
the preparation helper verifies actual OSC changes and replaces its regenerated
music with the frozen backing; the original `worn-shuffle-eight-bars-v2.scd`
then renders the combined input. Exact inputs, snapshots, scores, raw audio,
four logs and helper copies remain in the generated run directory.

Actual pinned native offline exports/renders passed. Event comparisons verify
only drum time/amplitude changes; sample/processor identities and backing
preservation are checked. Delivered audio is finite non-silent stereo48kfloat,
with expected lengths, clean endings and headroom (mix **−3.42dBFS**). Exact
settings, per-hit changes, hashes and check scope are in
`docs/stumble-eight-bars-v3.json`, the run's `timing-dynamics-checks.json` and
`verification.json`. No live/full-song/runtime-tier result is claimed.

## Previous production pass — worn V2 retained as the direction

`renders/worn-v2-jazbyoq5/` contains:

- `haunted-two-step-worn-v2-mix.wav`: new production, 22.096 seconds.
- `haunted-two-step-worn-v2-before-after.wav`: original first, worn version starts
  **22.896 seconds**; its groove enters at **23.25 seconds**. Total 44.992 seconds.
- `haunted-two-step-worn-v2-drums.wav`: processed drums at the actual candidate gain.
- `haunted-two-step-worn-v2-music.wav`: complementary processed music stem.

This pass uses the exact frozen six-channel V1 recording. It changes no notes
or scheduled placements. Drum processing adds soft biased saturation, low-mid
body, a darker top, short blurred reflections and quiet procedural surface
grain. Drums and music share restrained continuous media drift. The music has
a narrower stereo image and a darker, slightly driven body. These processing
amounts are assistant choices, rather than a claim of vinyl/tape hardware
emulation. No new samples, engine or plugin are involved.

The candidate is **+2.39 dB** relative to its raw processed output to match the
original's active-passage RMS. The original remains at its original gain; both
candidate stems receive the same compensation. This is a level-controlled
comparison, not a claim of identical perceived loudness.

User response: “That’s closer!” They requested looser drum timing and dynamics
on this same passage. This preserves the muddy production for the next test;
it does not imply approval of the full song or a finished rhythmic treatment.

The new source is `sketches/worn-shuffle-eight-bars-v2.scd`; it requires
`HTS_MUD_OSC` for the new OSC path and `HTS_SOURCE_RAW` for the frozen V1
six-channel recording. The export/render runs preserve inputs and logs in the
new take folder. The server renders eight channels: candidate, untouched
reference, processed drums and processed music. Use the pinned launcher and
filtered runtime as below, changing the server output count to `-o 8`.

Fresh offline checks establish exact sample identity of the reference with
V1 after the documented 0.1-second setup offset, correct duration, finite
stereo 48 kHz float delivery, headroom and clean endings. Candidate peak is
**−4.13 dBFS**. Actual source/settings/audio/log hashes, spectral measurements,
same-gain stem checks and reproduction details are in
`docs/worn-shuffle-eight-bars-v2.json` and the retained run's `verification.json`.
These are offline audition checks; no new live or full-song check is claimed.

## Earlier V1 — production character rejected

The frozen take is in `renders/shuffle-v1-0oorx1tn/`:

- `haunted-two-step-eight-bars-v1-mix.wav`: drums, bass, harmony and sparse vowel phrase.
- `haunted-two-step-eight-bars-v1-drums.wav`: the exact drum bus at its mix gain.
- `haunted-two-step-eight-bars-v1-music.wav`: the exact complementary music bus.

Each is 22.096 seconds: 0.35-second lead-in, 14.545 seconds of music and 7.2
seconds of release. The first groove arrives at 0.35 seconds. The key-rattle
layer enters at **8.25 seconds**. No gain compensation or separate normalization
was applied to the stems.

User feedback: “I think it's a bit too electro / precise / clean. Can you muddy
it up?” This applies to V1's production character. Individual notes, attacks,
harmony and the rhythm have not received separate acceptance/rejection.

## Musical proposal

The sampled kick and sixteen backbeats establish a two-step sentence. Fifty-eight
hat events use 62% sixteenth swing, different note lengths, restrained level/rate
changes and small repeatable timing offsets. A quieter rim/latch line moves in
three-sixteenth steps across that sentence, with gaps around backbeats. Chopped
break ticks answer the hats; key rattles join in the second half. The final bar
contains a small triplet pickup.

The original bass and sparse nonverbal vowel melody sit under/over two-bar fields:
**F#m9 → Dmaj9 → Amaj9 → E6/9**. Those notes, sample crops, tempo, swing amount,
orchestration and effects are the assistant's choices for this first audition.
There is no sampled Burial audio, borrowed melody or new lyric.

## Sources

The recorded sources already existed in this studio. No new library, plugin,
engine, account or voice inference was needed.

- Wave Alchemy's [MFB Tanzbar recordings](https://www.wavealchemy.co.uk/blog/free-mfb-tanzbar-drum-samples/):
  kick, hats, rim and clap. Musical recordings are permitted; raw and derived
  library one-shots remain local in the ignored `samples/private-tanzbar/`.
  The existing pinned `nix/lattice-bloom-sounds.nix` package supplies the upstream
  samples and bundled license.
- CC0 deadrobotmusic [break 1](https://freesound.org/people/deadrobotmusic/sounds/629051/)
  and [break 2](https://freesound.org/people/deadrobotmusic/sounds/629052/), reused
  from Open Windows and recut into snare/tick hits.
- CC0 [keys by MootMcnoodles](https://freesound.org/people/MootMcnoodles/sounds/426336/)
  and [latch by chewiesmissus](https://freesound.org/people/chewiesmissus/sounds/213394/),
  reused from Things That Answer. Break/object sources derive from public HQ MP3
  previews; their WAV containers do not imply original uploaded WAV quality.
- Existing prepared Hoshino Hanami / Lotte V vowel cycles from Between Two Steps,
  originating in Open Windows' LoveSong DiffSinger / EZv 2.0 / TABI take. The
  original generation, model and decoder credits remain with that source.

`samples/credits-v1.json` records exact source paths, hashes, crops, filters,
gains and dependency versions. `sketches/prepare-palette-v1.py` reproduces the
prepared palette from those local sources. Redistributable CC0 derivatives and
credited voice cycles have narrow exceptions in this track's `.gitignore`.

## Reproduce and verify

`sketches/shuffle-eight-bars-v1.scd` is an offline sketch, rather than a new live
track entry point. From the repository root, choose distinct absolute paths:

```sh
HTS_SCORE_OSC=/absolute/new-run/score.osc \
HTS_EVENT_TSV=/absolute/new-run/events.tsv QT_QPA_PLATFORM=offscreen \
  ./bin/sclang -D tracks/haunted-two-step/sketches/shuffle-eight-bars-v1.scd
nix --extra-experimental-features 'nix-command flakes' develop --impure \
  --file nix/runtime.nix --argstr projectRoot "$PWD" devShell -c \
  scsynth -m 32768 -N /absolute/new-run/score.osc _ \
  /absolute/new-run/raw-six-channel.wav 48000 WAV float -i 0 -o 6 -D 0
```

The actual delivered take compiled with pinned SC 3.14.1 and rendered six channels
in one offline pass: mix, drums and music. The package script parsed its actual
OSC, checked all 236 musical events against the trace, checked the sixteen
backbeats, and confirmed all twelve source buffers had matching free messages.
All delivered audio is finite, non-silent stereo 48 kHz float with a quiet final
half-second. Peaks: mix **−3.17 dBFS**, drums **−5.34 dBFS**. The exported stems
sum to the mix within 1.19e−7 sample amplitude.

The run retains frozen score/sample/runtime inputs, the six-channel raw, OSC,
events, compiler/server logs and `verification.json`. `docs/shuffle-eight-bars-v1.json`
contains the compact result and hashes. This is an unsupported new studio adapter;
the checks are explicitly offline audition checks. No live Emacs, interruption,
reevaluation, emergency-stop, full-song or runtime-tier result is claimed.

Work is uncommitted in a distinct track folder, based on 61faa95 (the actual input
manifest; the first issue description's f6e52e3 attribution was inaccurate). Other tracks are
preserved. [KOL-44](https://linear.app/kolmogorov/issue/KOL-44/track-sketch-haunted-two-step-sampled-eight-bar-shuffle)
holds the experiment and subsequent listening history.
