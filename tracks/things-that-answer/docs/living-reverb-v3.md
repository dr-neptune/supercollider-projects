# Living reverb V3 — slow colour and width

Accepted by the user and promoted to `../score.scd` as the main song. The
main audio aliases are `../renders/things-that-answer-main.mp3` and `.wav`.

The user prefers peak-focus B and specifically likes its expansive reverb.
This pass implements only the proposed slow tone-and-width movement. The
accepted phrase, percussion reduction, send envelope, predelay, reverb time,
main room, form, hinge gap and open ending remain unchanged.

## Listen

- Accepted B control: `renders/things-that-answer-living-reverb-v3-control.wav`
- With movement: `renders/things-that-answer-living-reverb-v3-motion.wav`
- Accepted full version: `renders/things-that-answer-full-song-living-reverb-v3.mp3`
  and `.wav`.
- Playable entry: `sketches/living-reverb-v3.scd`; use the project helper's
  `C-c r` / `C-c C-s`. Default is moving; `~ttaAlivePlay.("still")` selects control.

Both excerpts span the same eight bars,2:25.18–2:41.73, with the phrase entering
4.14seconds in. Identical8ms entry/350ms exit fades; both use gain1.0. The passage
RMS differs only0.000013dB, so no loudness compensation is applied. The control
PCM exactly matches accepted B. These are faded excerpts of continuous renders;
the complete song's natural release is checked separately.

The change is subtle and confined to the additional wet return. Listen to its
edges and decay around the words. Focused question: **does the movement feel
more alive while retaining the space and clarity you liked?** The user accepted this motion and selected it as main.

## Exact motion

From the existing extra return's creation at beat287.5:

- Wet-branch input low-pass:4800 →5800 →3900 →5200 →4800Hz at
  0/2.6/5.5/7.8/10.0seconds.
- Stereo width:1.25 →1.38 →1.17 →1.31 →1.25 at
  0/3.4/6.2/8.7/10.2seconds.

Smooth sine segments and unequal timing make a single non-looping gesture.
The existing room modulation,35ms predelay,1.8s decay and word-gap send swells
stay intact. No random seed, new notes/sources/engine, changed dry attack,
additional final-note hold or different call/reply gain envelope. Exact ranges
and timings are the assistant's choices under the approved direction.

The still/moving definitions share a motion control0/1. The accepted V2 source
and voice are untouched. A protected synchronous score call restores its prior
definition, and the live V3 player loads its chosen definition explicitly.
Thus the accepted B control remains available in the interpreter after a V3
audition. The original six-channel bus, seven buffers and group ownership
pattern remain in use.

## Evidence

Actual full pinned native renders are finite stereo48kfloat and210seconds after
removing32 extra silent server frames. Full peak−2.88dBFS, last200ms silent;
the accepted hinge gap remains exact silence. The control matches accepted B
sample for sample, and candidate PCM is identical before the extra return.
The motion produces a small but nonzero wet-tail difference; numerical success
does not establish its musical fit.

The contract failed before implementation, then passed. Every score row outside
definition bytes matches V2 exactly, including alternate buffer/bus/group IDs
and44.1/96k sample rates. Accepted V2's contract passed again. A fresh review
found a live global-definition leak in the initial wrapper; a targeted actual
private test failed, and the player was corrected. Final exported scores are
byte-identical to the already rendered OSC, establishing that this correction
does not change the audio. Historical initial playback and failing isolation
logs remain separate from final evidence in `living-reverb-v3.json`.

The final private-server run passed loading interruption, restart/replay,
explicit stop with an active return, natural completion of the full210s and
emergency stop with an active return. The loaded motion1 control was observed
twice, the accepted B definition stayed unchanged, and all owned synths,
seven buffers and the bus allocation were released. The private runtime was
removed. This exercises playback restart rather than a desktop editor reload.

No launcher/plugin/interpreter changes or new Emacs desktop verification are
claimed. Export with `TTA_ALIVE_SCORE_OSC` and `TTA_ALIVE_VERSION=still|moving`,
using the checkout launcher and filtered Nix runtime,48k stereo float and32-frame
server blocks. Frozen inputs, command logs and raw renders remain in the run
directory recorded by the evidence manifest.
