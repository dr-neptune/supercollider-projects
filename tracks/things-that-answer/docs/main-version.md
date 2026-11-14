# Accepted main version

The user accepted the slow reverb movement and requested that this version
become the main song. `../score.scd` now plays/exports the accepted complete
100-bar,116BPM,3:30 moving-reverb arrangement. No musical parameters changed.

Main audio: `../renders/things-that-answer-main.mp3` and `.wav`. The fresh main
render is sample-for-sample identical to the accepted V3 WAV. The MP3 is an exact
copy of the accepted listening file. WAV peak−2.88dBFS, stereo48kfloat,210seconds,
finite/non-silent, with the original gap and a clean ending. Only32 extra silent
server frames were removed from the full native render.

## Entry-point promotion

The old `score.scd` contained the initial eight-bar handover and was also loaded
by the later morph/hinge/full-song sketches. Its code is preserved in
`parts/handover-score-v1.scd`, with its relative root corrected and duration
captured locally. Historical handover/morph entry points now load that explicit
source, preventing a cycle when the new main loads the accepted full chain.

Main APIs `~ttaMakeScore`, `~ttaPlay`, `~ttaDuration` and `~ttaFiles` now refer to
the complete moving mix (210seconds/seven buffers). `TTA_SCORE_OSC` exports it;
full fixed-range exports accept bars1–100. Older mix/solo handover remains
available via `sketches/handover-eight-bars.scd` or its explicit source.

## Checks actually run

- Canonical contract failed on the old eight-bar default, then passed with exact
  score parity to `~ttaAliveMakeScore.("moving")`, including alternate live IDs
  and44.1/96k sample-rate forwarding.
- Actual shared-studio default rendered the complete100-bar main from frozen
  sources. Full integration passed with the matching frozen canonical contract.
- Fresh main PCM exactly equals the accepted V3 audio; copied MP3 hash unchanged.
- All six historical contracts passed: handover, morph, hinge, full V1, peak V2
  and living V3. Original historical evidence/hashes remain attributed to their
  original source revisions.
- Private canonical playback passed loading interruption, actual source reload
  and replay, active-return explicit/emergency stop, full210s natural completion,
  motion1 queries, definition isolation and complete owned-resource cleanup.
- Studio suite49tests passed; six main-profile tests passed. Other tracks retain
  eight-bar defaults.

Fresh read-only review found an older frozen-take compatibility regression:
the old profile name was now interpreted with the new210s duration. Added a
historical8-bar check profile and frozen adapter contracts for new takes. New
profile tests failed before that fix and passed after; actual integration of
the retained November8 handover passed again at20.9027seconds. Its original
block size and root-dependent contract are preserved. This is separate from
the new main integration, which passed at210.000667 raw server seconds.

The main entry uses the same accepted player and engines; no launcher/plugin
or interpreter change and no new Emacs desktop keypress test are claimed.
`main-version.json` records the frozen take paths, hashes and actual logs.

## Shared-worktree scope

The shared studio workflow is an existing untracked workstream in this checkout.
Its adapter/CLI/profile-check changes are working and verified here. The exact
promotion-only changes and tests are retained in `studio-main-promotion.patch`
so the music commit does not sweep that entire unrelated workstream into Git.
The main SuperCollider entry and its dependencies are committed normally and
can be played/rendered independently of the optional studio command.

Earlier sketch filenames, sources and audio remain available. The accepted V3
sound checkpoint is Git`76ee762`; promotion is an entry-point change rather
than a new musical candidate.
