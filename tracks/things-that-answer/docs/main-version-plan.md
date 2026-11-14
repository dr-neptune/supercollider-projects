# Promote accepted moving-reverb song to main

User: “yes, I like the movement! Let's keep this version and make it the main
version of the song.” This accepts living-reverb V3 and authorizes promotion;
make no musical changes.

- Preserve the old eight-bar score in `parts/handover-score-v1.scd`, adjusting
  its relative root and freezing its local duration. Point historical morph,
  handover sketch and handover lifecycle/contract at that explicit source to
  avoid recursion after `score.scd` becomes the full-song entry.
- Main `score.scd` loads accepted V3 setup-only, exposes `~ttaMakeScore` /
  `~ttaPlay` / `~ttaDuration` for moving/full mix, and exports via `TTA_SCORE_OSC`.
  Full export must match the accepted moving score with no scene changes.
- Replace canonical track contract with exact full-score parity/210s/motion
  checks; keep the historical handover contract under its own explicit name.
- Update the existing shared studio adapter to a complete100-bar fixed pass,
  with all actual musical dependencies and default count100. Its short-passage
  adapter is not retained under the main track name. Historical sketches still
  provide the original short listening passes. Preserve other adapters' defaults.
- Freeze inputs and render actual full main; compare PCM to accepted V3.
  Check sound/duration/headroom/ending, historical score contracts and default
  playback/export ownership. Record exact source-bound evidence.
- Update current README, listening journal/state and Linear; preserve previous
  renders and historical evidence without rewriting their hashes.

## Ledger

- [x] Canonical contract fails on the old eight-bar default.
- [x] Preserve legacy source, promote main and pass exact score parity.
- [x] Full native main render matches accepted V3; shared full adapter verified.
- [x] Historical regressions/playback and fresh read-only review verified.
- [x] Accepted main state/docs/Linear and Git checkpoint saved.
