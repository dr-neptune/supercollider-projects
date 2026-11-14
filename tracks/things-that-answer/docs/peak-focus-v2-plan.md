# Peak focus V2 — implementation and listening plan

User approved the proposed eight-bar peak experiment after a Git backup.
Accepted work was committed first as `006d44b` (Solresol/Things That Answer
sources, required CC0 recordings, credits and historical evidence only).
Other chats' changes were excluded. Ignored renders remain local and hashed
in the committed render manifests. Imported source HTML retains its original
whitespace and bytes; it was not reformatted to satisfy a whitespace check.

## Design

Preserve the complete 100-bar / 210-second form, all phrase notes/timing,
glass attacks, hinge, footsteps, harmony and unanswered ending. Implement
the first proposed refinement only: clearer phrase focus at the broad exchange
at beats288–304 (2:29.32–2:37.59). The longer build thinning and global spatial
changes remain possible later auditions, outside this focused pass.

Selected approach: keep the accepted score immutable and wrap its score builder.
Multiply only peak key/paper gains by0.70 (−3.10dB), preserving cuts and attacks.
Add one quiet, wide reverb return using the existing engine and foreground bus.
It blooms gently near word gaps and after the answer, with a delayed, filtered
body, leaving the dry attacks intact. Original main room remains unchanged.
Alternatives considered: removing the doubled accent layer outright would change
event structure; changing the full mix's room would affect accepted passages.

The exact gain, return levels0.025–0.10 and width1.25 are assistant choices for
this authorized audition. No new engine/sample, seven-note edit or global gain.

## Files and verification

- New `parts/peak-focus-space.scd`: one self-freeing `ttaPeakBloom` effect, no
  additional bus or buffer allocation, bounded tail and lagged return gain.
- New `sketches/peak-focus-v2.scd`: full playable/exportable baseline/focus score
  builders, forwarding runtime IDs/sample rate. Baseline has the same effect
  at zero gain; focus changes only the approved peak parameters.
- New `tests/things-that-answer-peak-focus.scd`: original rows retained exactly
  except the selected gains; all musical identities/210s ending unchanged;
  runtime IDs correctly forwarded and extra effect owned by the track group.
- New private-server lifecycle: loading interruption/replay/explicit stop/full
  completion/emergency stop of this new entry.
- Render actual pinned full baseline/focus mixes from frozen inputs. Check logs,
  duration/channels/finite audio/headroom/gap/ending. Derive aligned eight-bar
  comparisons around the peak, with identical boundaries/fades and recorded
  gain compensation. Retain a complete revised3:30 listening render.
- Fresh read-only review, evidence hashes and Linear/state update; deliver audio
  inline and ask whether the revised phrase is clearer without losing momentum.

## Execution ledger

- [x] Back up accepted progress before any new score edits: `006d44b`.
- [x] Write and run meaningful missing-variant contract (expected failure).
- [x] Implement the localized gain/space wrapper; pass score preservation checks.
- [x] Freeze inputs; render full baseline/focus and check their audio.
- [x] Exercise new effect lifecycle and request read-only review.
- [x] Save comparison/full draft/evidence and update Linear/listening state.
