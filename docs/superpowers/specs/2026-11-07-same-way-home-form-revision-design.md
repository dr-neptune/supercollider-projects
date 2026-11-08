# Same Way Home — form and foreground revision

> Historical 72-bar coordinates. The active main-chat spec is `2026-11-07-same-way-home-120-bars-design.md`, which maps these roles into the authorized >4-minute arrangement.

## User request and handoff

The user accepted the AM lead, asked for an academic critique of the current
song's structure, then requested a plan and full-song implementation using
Superpowers and sub-agents after updating Git and Linear. They subsequently
asked to send these instructions to the main chat. This side conversation has
no cross-chat messaging tool and prohibits sub-agents. It is handing off the
work rather than editing the score concurrently.

Main chat: `01a1b753-34c6-7011-a85a-31dae01f61fe`, host `local`.
Project: `/home/neptune/Documents/supercollider`; Linear issue: KOL-13.

## Baseline and scope

- Baseline commit: `0f8987ff755bafbfad502e14a1efff60fa789d71`.
- Main score: `pieces/same-way-home.scd`, SHA-256
  `e7c79891cc5954b5f1be2f28d86b75f85a9db649270f3fc86e830857ed233d5f`.
- Baseline render: `renders/same-way-home-am-full.wav`, 158.466 seconds.
- Current form: 72 bars at 116 BPM; intro 1–12, main 13–28, lamp 29–36,
  return 37–52, swell 53–64, arrival 65–72.
- A separate 112-bar / approximately four-minute proposal exists in KOL-13.
  It had not been implemented in this side conversation. Read the main chat's
  latest instructions before selecting the final length. This handoff does
  not cancel a later approved expansion. Bar numbers below refer to the
  current 72-bar version and must be mapped if expansion is authorized there.

## Musical intent

Give successive statements distinct roles: presentation, response, return,
preparation, climax and aftermath. Preserve the recognizable A–E–D material,
AM tone, round mono bass and linked kick pattern, sparse singer, and the lamp.
The four complete eight-bar lead statements currently offer little melodic
change. Variation should come primarily from omissions, register and the
handoff between parts. Earlier aggressive segmentation was rejected; retain
that constraint. Keep the harmonic language and the long spatial identity.

The first focused listening question is whether thinning bars 45–52 makes
the entrance at 53 and the voice at 57 feel more consequential without losing
the groove. Further decisions below are proposed starting settings, not
claims that the user approved these exact numerical choices.

## Proposed treatment in the current form

| Bars | Function and starting treatment |
| --- | --- |
| 1–4 | Keep lamp, backing and vocal preparation; withhold the AM counterline. |
| 5–8 | Bring counterline back around half its current level beneath the first vocal phrase. |
| 9–12 | Keep the second vocal phrase intact; counterline about 75% of current level. Preserve the twelve-bar opening. |
| 13–20 | Clear first hook statement. Keep lead and bass/kick; counterline about 35–50% of its present level. Retain this statement's high-register flourish. |
| 21–28 | Answer the hook. Alternate lead-led and counterline-led bars within the existing two-bar harmonies. Keep the final D cadence; omit or lower repeated high flourishes. Avoid literal duplication of the first eight bars. |
| 29–30 | Give the lamp the foreground. Withhold counterline; use only a held AM anchor or a short reply. |
| 31–34 | Preserve the sung phrase and pickup. Reduce AM activity; place an answer after the dry phrase ends, not continuously underneath it. |
| 35–36 | Brief instrumental answer and release into the return. |
| 37–44 | Recognizable hook return with the counterline restored. Lower or omit the earlier D5 flourishes so the later singer retains registral significance. |
| 45–48 | Withhold counterline; reduce lead to the opening part of each existing cell. Keep the accepted bass/kick pattern. |
| 49–52 | Sparse G-minor then D-minor fragments, retaining a clear D cadence. Let the final dense rush recede if it hides the gap. This is a restrained transition, not a new exposed glitch reconstruction. |
| 53–56 | Prepare the crest with fewer competing lead/counter events; retain the broad chord entrance. |
| 57–60 | Preserve the higher vocal as the culmination; do not add another simultaneous high-register lead peak. |
| 61–64 | Compose an aftermath: progressively remove counterline, thin the lead and reduce pad intensity over four bars. |
| 65–66 | Carry one recognizable upper D or an existing AM fragment over the boundary. Let pad energy fall in stages rather than dropping everything together. |
| 67–72 | Resume the quiet arrival and final vocal. Preserve the final E over the D-centred harmony and the existing release. |

## Constraints and acceptance

- Reuse existing engines and samples; no new software or voice generation.
- Preserve vocal samples, lyrics, pickups and timing unless a separately
  approved longer form requires relocating whole cues.
- Preserve the accepted bass/kick relationship and D-natural-minor pitch set.
- Keep earlier AM/FM and tape alternatives. The prior tape interludes are in
  a separate sketch, not already present in the current main score.
- Give one integrator ownership of shared score edits; other agents work in
  separate files or perform read-only analysis.
- Render actual audio with `bin/sclang`, using private audio resources and
  source hashes. Test interruption, reevaluation, normal end and emergency stop.
- Musical success depends on listening feedback; build success and waveform
  measurements alone do not establish musical fit.

## Approaches considered

1. **Redistribute existing material — recommended.** Withhold and restore
   voices, shorten selected statements and reshape the crest/arrival. This
   directly addresses the critique while retaining the accepted identity.
2. **Cut an entire eight-bar repetition.** This would shorten the present
   version by about 16.6 seconds, but conflicts with a possible longer-form
   goal and is not required for the first pass.
3. **Expand with new material immediately.** Appropriate only if the main
   chat has approved the four-minute plan. Additional duration still needs
   the hierarchy described here; simple extra repetitions would not solve it.
