# Haunted Two-Step Full Draft Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans inline. The user said
> “yes, let's roll with it!” after the form/warp discussion; proceed without
> another approval checkpoint. Preserve all existing sketches and takes.

**Goal:** Render a first complete four-minute song and a focused refrain → warp
→ return excerpt, with a stronger melody/harmony and the accepted palette.

**Architecture:** A new offline score loads retained native voices, an exact
derived recording of the accepted drum/kick layer, and existing sample sources.
An explicit 128-bar form develops pitched parts and two contrast sections;
native worn processing and selective dub sends supply continuity.

**Tech Stack:** Pinned bin/sclang / SC3.14.1, SC3 UGens, native NRT, stereo48kfloat;
existing scientific Python for preparation/audio evidence and existing FFmpeg.

**Spec:** Current chat's form proposal plus user-approved psychedelic warp,
sudden entrance/gradual escape, and V2–V5 palette decisions recorded in KOL-44.

## Constraints and rulings

- 132BPM; sections8+24+16+24+16+24+16bars;0.35s lead+7.2s release ≈4:00.28.
- Sound/rhythm acceptance is preserved. All newly composed melody, harmony,
  arrangement and exact balances are assistant choices awaiting listening.
- Existing sketches/main songs, shared runtime, editor buffers and takes remain
  unchanged. Only new track-specific files and current docs/state are edited.
- Ruling: stay in the shared music checkout using distinct new part/sketch files,
  as required by this project's concurrent-work instructions. No branch/commit,
  merge or publishing operation is part of this musical draft.
- Ruling: this is an offline musical draft, not a new live playback framework.
  Verify full form/audio/score resources; do not claim unrun live lifecycle or
  studio runtime-tier tests. No new studio adapter is being built.
- No new source/library/plugin; restricted drum derivatives stay local/ignored.

## Review focus

- The accepted drum recording must not contain old pitched backing.
- Warp starts abruptly at bar73; its final four bars restore melodic direction;
  the original shuffle returns at bar89.
- Melody remains identifiable across harmonically different sections.
- Processing order, buses, sample channels and buffer indices must agree.
- Full-song ending and edited excerpt exit must be described accurately.

## Tasks

- [x] Prepare an accepted drum/kick-only source with provenance and exact gains.
- [x] Create focused voice/processing and form parts plus an offline sketch entry.
- [x] Compile/export actual OSC and verify form/events/sample references.
- [x] Render the entire song; inspect logs, section levels, finite audio,
      headroom, endings, and the warp/return boundary.
- [x] Prepare full stereo WAV/MP3 and actual-master transition excerpt.
- [x] Request one read-only fresh review; address material findings and recheck.
- [x] Update README, compact state and KOL-44; audio ready for inline delivery.

## Execution ledger

- Started from the accepted V5 sound checkpoint; whole-song form is a first
  musical interpretation of the user-approved discussion. Earlier takes intact.
- No software unit tests mirror the composition. Actual exported-event and
  audio checks establish technical behavior; listening determines musical fit.
- Prepared the exact drum/kick-only source; assembled new native voices/form.
- Initial export stalled on a missing local `score` declaration. An isolated
  compile probe identified it; corrected the declaration and preserved the
  failed source/probes/logs in `renders/full-song-v1-go6sqm17/`.
- Full/standalone exports then completed:1113 musical notes,345 lead-voice notes,
 13 matching buffer allocations/frees, section/warp/return checks passed.
- Full240.277s and standalone65.732s native renders completed. Ruling: deliver
  the actual-master bars65–96 cut, not the fresh-state standalone render, to
  preserve inherited reverb/dub history. The edited excerpt is58.682s.
- Fresh reviewer found the preview-state mismatch above; resolved through the
  actual-master cut and an exact pre-fade sample-identity check. No other
  material defects reported. Review recorded in `full-song-v1-review.md`.
- One common+0.469dB gain matches the accepted main-refrain level. Full WAV peak
  −1.48dBFS; MP3 decoded/checked; both delivered files have clean endings.
