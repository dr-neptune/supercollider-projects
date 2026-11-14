# Things That Answer — 3:30 draft plan

> Execution: implement in this session. The user explicitly asked for the structure,
> the filled arrangement and 3:30 of rendered music; further design approval is
> unnecessary. Work in distinct sketch/test files in this shared checkout.

**Goal:** turn the accepted sixteen-bar hinge into a complete musical first draft.

**Architecture:** reuse the six prepared recordings, frozen street cell and existing
glass / FluCoMa / resonance / room voices. Embed the accepted hinge's musical
events intact at bars 49–64. Surround it with an introduction, taught refrain,
developing groove, expanded return and intimate coda. Keep the original score,
hinge and accepted previews unchanged.

**Spec:** latest user feedback accepts the hinge, requests an overall structure,
delegates filling the blanks and specifies 3:30. This replaces the unaccepted
5:08 length in structure-proposal-v2.md; its recognition arc remains useful.

**Tech:** pinned checkout SuperCollider, FluCoMa 1.0.10, NRT stereo 48 kHz float.
100 bars at 116 BPM = 206.896552 seconds; 0.35-second lead and 2.753448-second
release make exactly 210 seconds. Final release is the existing room's 2.5 seconds.

## Form and musical decisions

These orchestration decisions are the assistant's choices for listening, not
additional user approvals. Keep Dore milasi domi and Domi milasi dore's seven
notes and word gaps; fragments receive no claimed translation. No new source.

| Bars | File time | Role |
| --- | --- | --- |
| 1–8 | 0:00–0:17 | Close paper/latch, distant bus and the frozen phrase quietly planted; two glass fragments; walking gathers in the last four bars. |
| 9–24 | 0:17–0:50 | Teach the clear glass sentence twice, leave response space, then establish an answer. Cmaj9 → Am9 → Fmaj7(#11) → Cmaj9/E. |
| 25–48 | 0:50–1:40 | Three eight-bar waves. Footsteps become a groove; key/paper offbeats gain activity, bass changes inversion, glass progressively hands its body to the street. Leave air after complete sentences. |
| 49–64 | 1:40–2:13 | Accepted hinge, intact: familiar call/reply, early reply, stopped walk, one-bar gap, close objects, identical street cell exposed. |
| 65–84 | 2:13–2:54 | Five four-bar spans: street leads, walking cautiously returns, widest harmonic/object convergence, then instruments separate. The peak has one clear speaker at a time. |
| 85–100 | 2:54–3:30 | Close glass returns, pulse thins, last full sentence at bar95; expected reply slot stays empty. Physical street/paper activity continues into the release. |

Avoid both an unvarying two-bar phrase loop and a disconnected sample montage.
Use repeated rhythmic identities, voice-led glass voicings, bass pickups, short
object fills at section boundaries and changes of density. The reveal's source,
rate and gain remain identical to its earlier appearances.

## Files and interfaces

- New `sketches/full-song-three-thirty-v1.scd`: `~ttaFullMakeScore` with the
  existing score builder arguments, `~ttaFullPlay`, duration 210, setup/export
  variables `~ttaFullSetupOnly` / `TTA_FULL_SCORE_OSC`.
- New `tests/things-that-answer-full.scd`: duration, original hinge event identity,
  syllable timing, no fresh lead at the reveal, unfilled final reply, finite times.
- New `tests/things-that-answer-full-lifecycle.scd`: private-server loading,
  replay, stop, natural completion and emergency stop for this exact score.
- New full draft WAV and evidence JSON/logs in the track's existing folders.
- Update README / compact listening state and KOL-36 after evidence exists.

## Review focus

- Earlier accepted hinge events must survive insertion with their timing/levels.
- Bed and harmonic overlap may obscure the main speaker; measure section levels.
- Phrase FFT compensation must use the actual server sample rate.
- Final reply slot contains no scheduled complete lead or frozen sentence.
- Exact 210-second delivery must have a completed tail and finite stereo audio.

## Tasks

- [x] Write and run a missing-arrangement contract; expect exit1.
- [x] Compose the six spans, retaining the original hinge without editing it.
- [x] Compile score, pass the arrangement contract and render the actual full mix.
- [x] Check timing, section activity, gap, finite samples, headroom and ending.
- [x] Run the owned-server lifecycle for the new full entry; request fresh review.
- [x] Save source/audio hashes, structure, actual checks and user feedback in
  the track docs/state and Linear; deliver inline audio. No commit requested.
