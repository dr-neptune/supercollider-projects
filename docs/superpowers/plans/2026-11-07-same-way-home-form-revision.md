# Same Way Home Form Revision Implementation Plan

> Superseded for execution by `2026-11-07-same-way-home-120-bars.md` after the main chat authorized the full >4-minute update. This file preserves the original 72-bar handoff.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development when permitted, or superpowers:executing-plans otherwise. Steps use checkbox syntax for tracking.

**Goal:** Make the existing AM song develop through distinct phrase roles,
clearer foreground changes and a composed transition out of its climax.

**Architecture:** Retain the current score and instruments. Put form-level
gains, event-selection rules and register changes in a small helper so the
musical decisions can be reviewed independently of instrument code. One
integrator applies those decisions and owns the main score.

**Tech Stack:** Pinned SuperCollider through `bin/sclang`, existing native AM
and bass voices, existing VST keys/pad, DiffSinger samples, Git and Linear.

**Spec:** `docs/superpowers/specs/2026-11-07-same-way-home-form-revision-design.md`.

## Global constraints

- Read AGENTS.md, current main-chat instructions, Git status and KOL-13 first.
- The current baseline is commit `0f8987f`, 72 bars at 116 BPM. Reconcile the
  separate four-minute proposal with any later main-chat approval before editing.
- Preserve AM timbre, bass/kick hook, vocal samples, pitch language and release.
- No new packages. No wholesale segmentation. Keep earlier alternatives.
- Checkpoint the plan and update KOL-13 before implementation; commit verified
  implementation and update the issue afterward.
- This handoff does not authorize sub-agents inside the side conversation.
  The main chat may use them only under its own current permissions.

## Suggested sub-agent ownership in the main chat

- **Integrator:** main score and form helper; reconcile any shared edits.
- **Musical audit:** read-only review of phrase roles, pitches, vocal overlap,
  bass/kick preservation and the climax's register hierarchy.
- **Rendering/verification:** dedicated capture/test files, output names,
  private PipeWire runtime and server ports. Render a frozen source snapshot.
- The integrator owns Git and Linear updates to avoid conflicting writes.

## Task 1 — Establish the plan and baseline

- [ ] Confirm the latest intended form with main-chat context; document any
  mapping to an approved 112-bar expansion instead of silently changing scope.
- [ ] Preserve a baseline source/hash and the matching full render. Checkpoint
  this plan in Git and link it in KOL-13 before implementation.
- [ ] Prepare a short written score map showing each recurrence's role, using
  the spec's bar table. Record any changed musical decisions explicitly.

## Task 2 — Implement presentation, reply and preparation

**Files:** main score; proposed `pieces/same-way-home-form.scd`; focused tests
under `tests/` if the helper contains independently testable event logic.

- [ ] Establish tests/audits for form length, vocal cue positions, the unchanged
  bass/kick schedule and selected note gates/register limits before editing.
- [ ] Thin the opening counterline and distinguish the second hook statement
  through call-and-response and register instead of a second identical pass.
- [ ] Make the lamp and voice lead bars 29–36; restore the hook at 37–44.
- [ ] Implement the restrained 45–52 thinning, retaining the bass/kick anchor
  and harmonic cadence into bar 53. Keep a reference mode or source snapshot.
- [ ] Compile and render bars 45–56 with sufficient lead-in/release. Also render
  the lamp passage if its vocal overlap changes. Compare at similar levels.
- [ ] Audit every altered pitch and event selection. Verify the original
  vocal cues and bass/kick alignments remain intact.

## Task 3 — Shape the climax and arrival

- [ ] Make bars 53–56 preparation, 57–60 culmination and 61–64 aftermath.
- [ ] Reserve high-register material for the vocal culmination by withholding
  repeated earlier flourishes, without removing the hook's identity.
- [ ] Carry one D-centred tone or familiar fragment across 65–66 and taper the
  pad gradually. Preserve the final vocal, E-over-D colour and ending release.
- [ ] Render bars 61–72 to test the complete handoff and ending. Check that the
  bridge is audible but does not create a new competing climax.

## Task 4 — Full verification, review and checkpoint

- [ ] Freeze source hashes and render the complete arrangement. Check all
  boundaries, expected duration, finite stereo audio, headroom and clean ending.
- [ ] Exercise load interruption, reevaluation during AM/vocal playback,
  natural completion and CmdPeriod/emergency stop with the project launcher.
- [ ] Review the whole change against the spec. Use an independent reviewer
  if the main chat permits sub-agents; otherwise record author self-review.
- [ ] Save descriptive full and excerpt WAVs in `renders/`; put measured
  results, actual checks and source hashes in the project's sample metadata.
- [ ] Commit the scoped implementation and update KOL-13 with the commit,
  previews, decisions, checks and outstanding listening questions.
- [ ] Present the audio in the main chat. Ask whether the reduced lead activity
  before the crest improves its arrival while keeping the groove recognizable.

## Review focus

- The 112-bar proposal must not be mistaken for implemented or approved scope.
- Singer pickups and complete phrases must survive any section relocation.
- Event filtering must preserve the D cadence and avoid accidental new pitches.
- Bass/kick alignment and the selected AM sound must survive form edits.
- A smoother ending must still lose energy; a bridging tone must not prolong
  the climax or hide the final word.

## Handoff status

Prepared in the side conversation at the user's request. No arrangement source
edits or new audio renders have been made for this revision. Direct cross-chat
messaging is unavailable; the main chat can read this file and its linked spec.
