# Compact Haunted Two-Step Implementation Plan

> Execute inline with executing-plans. The user approved the compact form and
> authorized implementation; preserve concurrent files and existing takes.

**Goal:** Render the96-bar song and actual-master warp/return listening excerpt.

**Architecture:** Reuse accepted compiled note engines, arrange source-note
blocks, apply retained music wear/blend, and combine accepted rhythm stems with
continuous native ghost processing and section automation.

**Tech Stack:** pinned bin/sclang/SC3.14.1 NRT, retained SC3 UGens, existing
scientific Python environment. No new software/library/engine installation.

**Spec:** `docs/compact-song-v9-design.md`, which records the approved chat form.

## Global constraints and rulings

-132BPM,96bars, exact8/16/8/16/16/24/8 section lengths;10.24s tail.
- Distinct track-specific files in the shared checkout, per music AGENTS.md;
  preserve other tracks, editor buffers, current sources, ignored takes.
- Worktree/branch/commit steps from general software workflow are not applied:
  this is the authorized music arrangement in the user's shared audio checkout.
- No new software behavior framework or studio adapter. Actual exported note/
  automation contracts and rendered audio are the meaningful checks; do not
  write tests that simply mirror score generation. No commit/publish requested.
- Keep prepared derived drum samples private/ignored and frozen in each run.
- Native offline processing only; do not claim unsupported studio tiers/live
  lifecycle or fresh tests of unchanged motion code.

## Review focus

1. Final source0–32 fugue survives intact across return/outro; cadence resolves.
2. Early kicks survive loop preparation; seam shaping does not touch attacks.
3.16-bar half-speed warp consumes exactly8 source bars; full-speed return aligns.
4. Full-song levels stay near accepted V8; voice/FX development does not
   accidentally reproduce the old overly loud melody.
5. Preview comes from final master with inherited FX, and is labelled an edited
   exit. Full tail, finite samples, headroom, sources/resources are verified.

## Tasks and evidence ledger

- [x] Task1: Prepare frozen sources, note map and section/automation plan.
  Interface: run/sources/{core,shaker,music}.wav, arranged-notes.json,
  native guide.osc and source manifest. Check: source hashes, exact note
  provenance, monophony and continuous final158 notes, explicit boundary edits.
- [ ] Task2: Compile/render music and native full-song compositor.
  Interface: full.osc/full.wav, musical traces, stereo full mix/stems and
  actual-master excerpt. Check: actual score controls/buffers/section timings,
  calibration/headroom/duration/endings, exact excerpt interior identity.
- [ ] Task3: One fresh read-only review of spec, sources, score and evidence.
  Address material findings once; preserve diagnostic history and rerun checks
  affected by fixes. Review may run while independent delivery checks proceed.
- [ ] Task4: Recheck deliverables/frozen hashes; update README/state/Linear and
  present both audio files with one musical listening question.

Pre-flight interfaces: Task1 writes source paths consumed by Task2; all paths
must be absolute and source snapshots immutable. Task2 writes the final master
used by Task3/4; excerpts must be regenerated if the master changes. Record
actual outcomes below; no old render's verification is attributed to this one.

### Execution ledger

- Task1 complete: source stem sums, unchanged158-note originals, two documented
  dub boundary cuts, monophonic arranged lines and full158-note final block
  verified. Sources/notes/cues retained in first run.
- First run `compact-song-v9-zq28d8b2`: guide, blend and full native renders and
  all WAV audio checks succeeded. Optional MP3 packaging failed because ffmpeg
  was absent from the shell PATH. The existing older song packager identifies
  its installed Nix9.0.2 binary. Use that exact binary and record its hash;
  no install/runtime change. Keep the failed run and its WAVs/logs. Rerun with
  corrected explicit tool lookup so final manifests describe one complete run.
- Fresh reviewer found a real80ms phase lag during half-speed playback: applying
  the source lead to rate changes stretched that lead. A new actual-OSC grid
  check failed on r2pfr_1s, captured in checks/warp-grid-red.log. Keep gain/filter
  openings early but put both rate changes on musical downbeats. Add measured
  core-attack checks at bars9/49/57/65. Final completion/fix evidence is recorded
  separately in compact-song-v9-execution.md so frozen plan hashes stay stable.
