# Living reverb V3 — focused listening pass

User approved implementing the first suggested experiment: slow wet-tail tone
and width movement on the same eight-bar peak. Accepted B (peak focus V2,
commit5eb9b95) and its expansive level remain the control. No new call/reply
tail shapes or longer final-note gesture in this pass.

## Design and exact choices

Keep all V2 notes, sources, gains, sends, predelay, decay, gate automation,
routing and ownership. Make a separate definition of the existing extra return
with two smooth non-looping contours, measured from its creation at beat287.5:

- Wet-input low-pass:4800 →5800 →3900 →5200 →4800Hz at0/2.6/5.5/7.8/10.0seconds.
- Width offset:0 →+0.13 →−0.08 →+0.06 →0 at0/3.4/6.2/8.7/10.2seconds;
  added to accepted width1.25, giving1.17–1.38.

Use smooth sine curves and deterministic timing. Different contour lengths
avoid a repeated pulse; no stochastic seed or delay/size/decay modulation.
The wet branch alone changes; the dry attacks and main room remain untouched.
These ranges/timings are assistant choices under the approved direction.

Selected approach: separate voice/sketch wrapping V2's existing score. The
control uses the same graph with motion0; candidate motion1. A zero-motion PCM
comparison must match accepted B. The player follows V2's ownership pattern but
selects its definition explicitly, preserving accepted B's interpreter control.

## Files and checks

- `parts/living-reverb-space.scd`: definition factory, same SynthDef name/controls
  plus motion flag; defaults selected per exported score.
- `sketches/living-reverb-v3.scd`: still/moving variants, original score rows and
  ownership pattern retained; `TTA_ALIVE_SCORE_OSC` / `TTA_ALIVE_VERSION` exports.
- Contract: every V2 event identical except the extra return's definition bytes;
  exact event counts, unique IDs,210s ending, unchanged amount/width messages,
  invalid variant handling and alternate allocation/rate forwarding.
- Actual paired pinned NRT renders; verify accepted-B identity at motion0,
  unchanged pre-effect audio, finite stereo/headroom/gap/ending; aligned eight-bar
  comparison with identical fades and measured gain compensation if needed.
- Private playback checks reuse V2 harness and explicitly query motion1 in the
  loaded effect; preserve passing/failed logs and source/audio hashes.
- Fresh read-only review, compact state/Linear update and inline A/B delivery.

## Ledger

- Review found the first live wrapper left a moving definition in V2's global
  control. An actual private regression failed on that behavior. Replaced the
  wrapper with an explicit player selection using the established ownership
  pattern; original V2 source remains unchanged. Final exported OSC bytes are
  identical to the already rendered scores, so the audio is unchanged by this
  playback correction. Retain initial playback evidence as historical only.
- [x] Missing-variant contract fails before implementation.
- [x] Voice/sketch implemented; event-preservation contract passes.
- [x] Paired full renders and aligned eight-bar audio verified.
- [x] Actual private playback and fresh review completed.
- [x] Evidence, Git checkpoint and listening memory saved; audio delivered.
