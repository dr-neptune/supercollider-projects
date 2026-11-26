# Same Way Home — the lamp reply

The user selected a tighter structure with a close, intimate central encounter. This version has 160 bars at 156 BPM and a twelve-second release, approximately 4 minutes 18 seconds. The existing cloudlike major harmony, round bass and footwork palette carry the walker's affection for the lamp.

| Time | What changes |
| --- | --- |
| 0:00–0:25 | Arrival. A short walking irregularity leaves space for the first A–E–D lamp answer. |
| 0:25–1:26 | The exchange grows into two waves of the familiar groove. The second-bar gaps anticipate the lamp answer. |
| 1:26–2:03 | The walker pauses. Chord voicings become smaller, reflections shorten and the stereo image narrows. The lamp replies close by, followed by the second complete vocal phrase. |
| 2:03–3:29 | The bass adopts the lamp's A–E–D contour three octaves lower. The percussion takes up its timing. Piano and synth carry memories of the encounter as the groove develops. |
| 3:29–4:18 | One final recognition opens into continuing footsteps. E and A remain above the ending, suggesting the common tones of Open Windows. |

The lamp identity is the same three-note cell at the opening, in the central exchange and in the changed return. Four complete sung statements replace the earlier nine. Other vocal appearances are short fragments. The exact voicings, phrase placements and E/A ending are composition choices under the accepted structural direction.

## Playback

Evaluate the saved `score.scd` through the project launcher or the Emacs reload helper. `~swiPlay.(0, 160)` plays the complete form; `~swiStop.()` stops its owned performance. Arguments select a zero-based start bar and bar count. `SWI_SCORE_OSC` exports the same performance, with optional one-based `SWI_START_BAR` and `SWI_BARS`.

`render.py` retains the existing `prepare`, `capture`, `lifecycle`, `finish` and `all` stages. Supply a new `--work` directory and the active checkout through `--project`; use the project Python environment with NumPy and SciPy. It freezes the source/sample/runtime inputs, compiles with `bin/sclang`, renders with the pinned server and checks the result.

The full delivery and diagnostics are in `tracks/same-way-home/renders/lamp-return-full-v3/`. Earlier diagnostic takes are retained. The compact `verification.json` records the exact source/audio hashes and completed checks. Live checks cover bars 65–88, including the close encounter and the return, through the project interpreter and a private audio server. They exercise interrupted loading, reevaluation, invalid range handling, stop and natural completion. Interactive Emacs keystrokes are outside that check.

## Sources

This arrangement uses the existing cloud synths and circuit drums, the project A–E–D motif, the Hanami/Lotte V DiffSinger performances and the prepared Salamander D5 recording. No new engines or recordings were downloaded.

Hanami LoveSong AI for DiffSinger Beta 2 carries the existing CC BY 4.0 model attribution and EZv rendered-audio terms. See `samples/same-way-home-diffsinger.json` and `samples/same-way-home-singer-returns.json`. Salamander Grand Piano V3 is by Alexander Holm, with retuning by Markus Fiedler and mapping by kinwie, under CC BY 3.0. Its prepared source is documented in `samples/same-way-home-tape-global.json`. The retained wet motif's provenance remains in `samples/footwork-dub/cloud-motif-wet.json`.

## Verification scope

Score checks cover the 160-bar form, four complete vocals, shared lamp cell, transfer into the bass, sample bounds, chronological events, unique bass starts, overlapping-note release behavior, exact processor ordering, selected-passage restoration and source ownership. Full audio checks cover finite stereo 48 kHz data, duration, headroom and the silent ending. Musical acceptance of the completed realization comes from listening feedback.
