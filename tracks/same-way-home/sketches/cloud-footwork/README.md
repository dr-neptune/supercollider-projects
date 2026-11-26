# Same Way Home — Cloud / Footwork

The full arrangement follows the user's approval of the footwork/dub preview and the brighter major-key listening pass. It runs 176 bars at 156 BPM, approximately 4 minutes 43 seconds including the twelve-second release.

F-major ninths and sixths, B-flat Lydian colours, suspended inversions and flowing phrase answers give the song its major character. The A–E–D hook passes between the cloud lead, a printed wet melody and short vocal cuts. Long bass holds and overlapping note releases retain the accepted cloudlike articulation. Complete sung phrases return in the spaces between rhythmic developments.

## Listening map

| Approximate time | Section | Development |
| --- | --- | --- |
| 0:00 | First light | Major harmony, the cloud hook and the complete opening vocal. |
| 0:25 | Footsteps | Vocal cells draw the kit into the first footwork passage. |
| 1:02 | Echo crossing | A long dub transition with a thinner chord bed. |
| 1:14 | Open street | Broader major harmony, piano answers and a renewed groove. |
| 1:51 | High windows | Suspended harmony and a quiet half-pulse. |
| 2:16 | Through the square | Higher melodic answers and displaced rhythm cells. |
| 2:52 | Still air | Exposed voice, warm suspended chords and a longer rhythmic gap. |
| 3:17 | Homeward | The most developed groove gradually opens into the singer. |
| 3:54 | Light everywhere | A clear final major statement. |
| 4:12 | Door ajar | Thinning rhythm, falling melodic answers and the final F-major release. |

The central drum and bass gaps occupy bars 43–46 and 117–124. Dub feedback continues through these spaces. The chord level moves smoothly over 1.5 seconds, giving the echoes and singer room between sections.

## Play and render

Evaluate the saved `score.scd` through the project interpreter, or use the project's Emacs reload shortcut in that buffer. `~swxPlay.(0, 176)` starts the whole song and `~swxStop.()` releases its resources. A zero-based first bar and a bar count select a shorter performance.

`render.py` supports `prepare`, `capture`, `lifecycle`, `finish` and `all`. Supply a new `--work` directory, the main checkout through `--project`, and optional one-based `--start-bar` / `--bars` values. Use the project's Python environment with NumPy and SciPy. The renderer freezes the source, samples and runtime recipes before exporting through `SWX_SCORE_OSC` and the pinned project server.

The full take lives in `tracks/same-way-home/renders/cloud-footwork-full-v3/`. Its input hashes, logs, audio and verification are retained together. The compact `verification.json` beside this file records the completed checks. Independently rendered passages reconstruct active notes and start fresh effects. Excerpts cut from the full WAV preserve the full performance's effect history.

## Source credits

The arrangement reuses the project cloud synthesizers, synthesized circuit drums, the wet A–E–D melody print, the Salamander D5 piano sample and four existing Hanami singer performances.

- Hanami / LoveSong AI for DiffSinger Beta 2 is voiced by Lotte V. The voice model uses CC BY 4.0, with the existing EZv decoder's rendered-audio permissions. Generation and attribution records remain in `samples/same-way-home-diffsinger.json` and `samples/same-way-home-singer-returns.json`.
- Salamander Grand Piano V3 is by Alexander Holm, with retuning by Markus Fiedler and mapping by kinwie, under CC BY 3.0. The prepared D5 sample is documented in `samples/same-way-home-tape-global.json`.
- The wet melody print is synthesized from the project composition. Its render, calibration and source hashes remain in `samples/footwork-dub/cloud-motif-wet.json`.

## Decisions

The user approved the genre direction and the brighter major harmony. The 176-bar form, exact voicings, ornaments and section balances are compositional choices made for this full version. The new bar count retains the greater-than-four-minute length at the faster tempo. Final full-song listening remains the next musical check.
