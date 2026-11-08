# Same Way Home 120-bar Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development. Steps use checkbox syntax for tracking.

**Goal:** Implement the approved structural handoff as a catchy song with more than four minutes of written music.

**Architecture:** One score integrator owns the form helper and main score. A separate worker owns capture/verification tooling and rendered metadata after the score is frozen. The controller owns Linear and branch integration. Review each task before proceeding and review the full change before delivery.

**Tech Stack:** Existing pinned SuperCollider via bin/sclang, native AM/bass, VST piano/pad, DiffSinger WAVs, private PipeWire, Python audio checks, Git/Linear.

**Spec:** `docs/superpowers/specs/2026-11-07-same-way-home-120-bars-design.md`.

## Global Constraints

- Reuse existing engines and samples; no new packages or voice generation.
- Preserve AM timbre, native round mono bass, linked kick hook, and D-natural-minor pitch set.
- Preserve the twelve-bar lamp-backed intro, all vocal samples, levels, pickups, and internal phrasing; only later cue positions move.
- Keep earlier alternatives and unrelated dirty files intact; one owner edits shared score files.
- Preserve the 8.5-second ending release and final E-over-D colour.
- Avoid constant exposed segmentation; use omissions, register, dialogue and contrast.
- Use bin/sclang, private audio runtime/ports, frozen source hashes, actual audio captures.
- Deliver short in-context previews, verified full WAV/MP3, lifecycle evidence and scoped Git/Linear updates.

## Review Focus

- Section boundaries must remain correct after the expansion; no old section-index or hardcoded bar assumptions.
- Whole vocal pickups must play at 118/380/462 quarter-note cue starts, with the final phrase surviving the taper.
- All sounding bass attacks must coincide with kicks; hook pitches/groove remain recognizable.
- Selective note gates cannot create out-of-scale pitches or remove the closing D cadence and E-over-D ending.
- Async load, notes and cleanup must survive reevaluation and emergency stop without leaked nodes or buffers.

### Task 1: Compose and integrate the 120-bar form

**Files:** Modify `pieces/same-way-home.scd`, `openutau/same-way-home-vocal-plan.json`; create `pieces/same-way-home-form.scd`, `tests/same-way-home-form.scd` and optional closely scoped test runner. Do not modify singer-return defaults used by older sketches; remap copies in the main score.

**Interfaces:** Form helper defines named sections, per-bar role/gains and event selection used directly by the main playback scheduler. Expose pure form decisions for language-only tests; keep rendering/engine code out of the helper. Renderer in Task 2 loads the ordinary main score from a frozen snapshot.

- [x] Read the spec and existing scheduler; create meaningful failing behavioral checks before helper implementation. Assert 120-bar total and boundaries 1,13,29,37,53,61,77,85,109; cue starts 118,380,462; intro/culmination/arrival role behavior; hook/bass invariants.
- [x] Implement the spec table and coordinate map. Compose a distinct related middle and gradual build. Preserve the actual bass/kick event relation wherever the pulse plays, using sparse paired accents elsewhere.
- [x] Remove old bar-index assumptions from harmony, singer space, arrival final note and pad envelope. Reserve high register for the relocated vocal; ensure a staged aftermath/arrival.
- [x] Run language-only checks with `QT_QPA_PLATFORM=offscreen bin/sclang -D tests/same-way-home-form.scd` and compile the main score without starting playback via Interpreter.compile. Verify changed pitches/event gates against D natural minor. Inspect complete diff and document results.
- [x] Update the vocal plan with current coordinates, leaving source samples and historical measured results clearly distinguished. Commit only Task 1 files, report changes/checks/concerns to controller.

### Task 2: Render, verify and prepare listening exports

**Files:** Create a reusable `bin/render-same-way-home` tool (or scoped Python runner), `samples/same-way-home-120-bars.json`; outputs `renders/same-way-home-120-bars-full.wav`/`.mp3` and three descriptively named excerpts. Capture scripts/logs/frozen copies live under this plan's scratch directory or a unique /tmp directory.

**Interfaces:** Consume frozen Task 1 score and its real form helper/cues. No musical edits. Existing `/tmp/swh-am-full/run-sc.py`, `capture.scd`, `lifecycle.scd` demonstrate private PipeWire and timing-impulse capture; adapt deliberately, not by assuming old duration. Keep recorded beginning aligned to musical playback using a separate timing channel.

- [x] Freeze all score/helper/sample hashes. Render the actual full performance through bin/sclang with private PipeWire/ports and a bounded timeout long enough for loading + 120 bars + tail. Record log of section boundaries and natural cleanup.
- [x] Audit actual scheduled bass/kick/pitched events (test-only instrumentation or equivalent); check pitch set, bass alignment, cue starts, whole phrases and all section boundaries.
- [x] Verify float capture and final exports: stereo 48000 Hz, finite/non-silent, peak below 0.94, more than 240 seconds of music, expected approximately 256.8-second full file, silent final half-second. Decode/check MP3 too. No loudness normalization of excerpts.
- [x] Extract breakdown into middle (bars 57–64), final crest (93–100) and aftermath/arrival (105–112), with context/release fades as needed; document exact entry times and any excerpt-only fade.
- [x] Exercise load interruption, reevaluation during AM/vocals, natural completion and emergency stop with the project launcher, preferably through Emacs batch. Verify zero synths/buffers and no runtime errors. Log any known harmless startup warnings explicitly.
- [x] Save reproducible paths, source hashes, durations/peaks/cue checks and commands in metadata. Commit only Task 2 tooling/metadata (render audio remains ignored); report results.

## Controller completion

- [x] Review each task's exact diff and evidence; route fixes to its implementer.
- [x] Full-branch review against spec and final source hashes. No redundant full render unless source changed.
- [x] Update KOL-13 description and handoff document with actual 120-bar status, previews, verified metrics and commit links. Preserve historical references as historical.
- [x] Push the scoped feature branch if possible; do not merge to main. Deliver inline previews and full render, source link and concise verification.


## Execution record

- Plan checkpoint: `a80b01c`; composition: `e3d8ab1`; full capture and evidence: `c7f5bd1`; runner safety fixes: `3ab20a5`.
- Task reviews approved the composition and the final render helper. The render review found two defects, fixed with regression tests: cleanup of descendant sessions and reuse of stale capture data. Real Emacs child-session behavior is covered.
- 120 bars at 116 BPM: 248.276 seconds of music. Full listening file is 257.376 seconds including the 8.5-second release and 0.6-second capture allowance.
- Main score SHA-256: `55a8bd61d5647f581a0534bbbd2c61e402d61c50240d44173c5fa5ecc065407d`.
- 2,136 SC form checks and 15 Python render-helper tests pass. Actual playback matched 872 pitched calls and 217 bass/kick pairs. The three singer cues and final E over held D were checked. Stereo 48 kHz WAV peak 0.329106; decoded MP3 peak 0.329788; silent final half-second.
- Full playback, loading interruption, reevaluation during AM/vocals, emergency stop and resource cleanup passed. Emacs was exercised in batch through the project launcher; interactive keypresses were not simulated.
- Current evidence and listening paths: `samples/same-way-home-120-bars.json`. All five exports and source hashes were checked again after runner fixes. The original capture stays tied to its historical runner at `c7f5bd1`; no provenance was restamped.
- Known environment notices (realtime scheduling priority, normal-priority sfizz loading and VST parameter metadata) are retained with the evidence. No audio errors or xruns were found.
- Full MP3 and all three previews are attached to KOL-13. Musical acceptance awaits listening feedback, particularly the new middle and final return.

- Final whole-branch review approved after export publication was moved behind complete validation, protected by a destination lock and rollback. Fifteen Python tests now cover process cleanup, capture provenance and publication failures/concurrency. Vocal-plan status now links completed verification; its original capture-time hash is intentionally retained in historical metadata.
- The composition and all five audio exports remain byte-identical to the verified take through the tool fixes. Final delivery uses a pushed feature branch; main was not merged.

## Integration decisions

- Used 120 bars instead of 112 so written music itself exceeds four minutes; the additional eight bars develop the final return (16.55 seconds).
- Used a dedicated branch in the existing checkout to preserve the active runtime and parallel assets. Staging was scoped to this work; unrelated README, flake and instrument experiments remain outside these commits.
- Treated the explicit request as authorization for both the structural handoff and the full-song expansion, proceeding through previews and verification without another approval gate. Musical adjustments remain reversible through Git and the preserved baseline.
