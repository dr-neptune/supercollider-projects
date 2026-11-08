# Same Way Home — 120-bar structural revision

The main-chat request authorizes implementing the KOL-13 handoff, short previews,
and a verified full song longer than four minutes using Superpowers/sub-agents.
This spec supersedes the handoff's 72-bar coordinates and the earlier 112-bar
proposal. It is the integrator's concrete interpretation of the latest request.

## Baseline and length

- Baseline: commit `8f0d001`, main score SHA-256
  `e7c79891cc5954b5f1be2f28d86b75f85a9db649270f3fc86e830857ed233d5f`.
- Preserve that version in Git and its existing listening exports.
- 120 bars, 4/4, 116 BPM: 248.276 seconds of music and the existing 8.5-second
  final release, approximately 4:17. The music itself exceeds four minutes.
- The additional eight bars beyond the previous proposal belong to the final
  return, allowing presentation, preparation, vocal culmination and aftermath.

## Form and musical decisions

| Bars | Role | Treatment |
| --- | --- | --- |
| 1–12 | Leaving | Preserve lamp-backed intro and vocal notes/timing. Counter silent 1–4, half level 5–8, three-quarter level 9–12. |
| 13–20 | Presentation | Recognizable A–E–D hook and accepted bass/kick. Counter at 45%; retain first high flourish. |
| 21–28 | Reply | Alternate lead-led and counter-led bars in each two-bar harmony. Keep final D cadence; lower repeated high flourishes. |
| 29–36 | Lamp | Lamp/singer foreground. Sparse AM anchors 29–30, reduce activity 31–34 under the whole vocal, answer 35–36. |
| 37–44 | Hook return | Restore counter; withhold highest repeated flourish to reserve register for singer. |
| 45–52 | Withdrawal | Remove counter, retain opening fragments and shared bass/kick pulse. Sparse G then D closing cells. |
| 53–60 | Breakdown | Round bass, sparse half-time synthetic percussion, lamp fragments; lower shared effect return while preserving long tails. |
| 61–76 | Contrasting middle | Related F–E–D answer in two evolving eight-bar phrases over lamp harmony. First spacious, second with interlocking counter replies. Same instruments and D-natural-minor palette. |
| 77–84 | Build | Recover A–E–D fragments, progressively restore pulse and counter. Preserve a breath before the return. |
| 85–92 | Final hook | Clear original hook and kick/bass groove, broader accompaniment. |
| 93–96 | Crest preparation | Broad chords, fewer lead/counter events; hold back highest notes. |
| 97–100 | Culmination | Existing high DiffSinger phrase; no competing high lead peak. |
| 101–108 | Aftermath | Remove counter, thin melody and taper pad progressively. |
| 109–120 | Arrival | Carry one D-centred fragment across 109–110; gentle staged pad taper, quiet lamp and final vocal. Final E over sustained D foundation, last two bars for release. |

## Coordinate reconciliation

Handoff 1–52 retains its coordinates. Old crest 53–56 maps to 93–96,
57–60 to 97–100, 61–64 to 101–104 with another four bars of aftermath.
Old arrival 65–66 maps to 109–110; the final echo moves from 69–70 to
117–118. Lamp answer stays 31–34. Preserve whole sample pickups: cue starts
118, 380 and 462 quarter notes respectively (old starts 118, 220 and 270).
The samples include four pickup beats; preserve their internal timing.

## Binding constraints

- Reuse existing engines and samples; no new packages or voice generation.
- Preserve AM timbre, native round mono bass, linked kick hook, and D-natural-minor pitch set.
- Preserve the twelve-bar lamp-backed intro, all vocal samples, levels, pickups, and internal phrasing; only later cue positions move.
- Keep earlier alternatives and unrelated dirty files intact; one owner edits shared score files.
- Preserve the 8.5-second ending release and final E-over-D colour.
- Avoid constant exposed segmentation; use omissions, register, dialogue and contrast.
- Use bin/sclang, private audio runtime/ports, frozen source hashes, actual audio captures.
- Deliver short in-context previews, verified full WAV/MP3, lifecycle evidence and scoped Git/Linear updates.

## Acceptance

Check boundaries and total length, every changed pitched event, bass/kick
alignment, complete relocated vocal phrases, finite stereo 48 kHz audio,
headroom and silent ending. Exercise loading interruption, reevaluation during
AM/vocals, natural completion and emergency stop. Listening feedback remains
the authority on musical fit; technical checks alone cannot establish it.

Use short previews of the breakdown/middle, the final vocal crest, and the
arrival. They can be extracted from a verified full capture without changing
gain. Keep enough lead-in and release to hear each transition.
