# Same Way Home — shoegaze, footwork and dub

This 40-second listening experiment follows the November 14 request to make the cloud remix more surprising through genre fusion. The user chose this direction for an audition. The exact tempo, chord voicings, cuts and transitions are composition choices awaiting listening feedback.

## Listening map

| Time | Change |
| --- | --- |
| 0–5.5 seconds | Suspended harmony, connected round bass and the printed A–E–D cloud melody. |
| 5.5–9.4 seconds | A vocal fragment introduces the syncopated cell. |
| 9.4–18.6 seconds | Kicks answer the vocal accents. Straight and triplet subdivisions alternate, and the wet melody becomes chopped material. |
| 18.6–21.7 seconds | New drum and bass attacks stop. Existing releases and filtered dub feedback carry the gap. |
| 21.7–34 seconds | A more open version of the groove returns. The intact first sung phrase enters around 24 seconds. |
| 34–40 seconds | The instruments release into the effects tail. |

The clock runs at 156 BPM. Harmony and bass keep long holds. The D4 vocal cuts sometimes rise a perfect fifth to A4. The complete phrase retains its original pitch and timing, starting at source second 1.78 so its first consonant survives. The final harmony opens into F major with added sixth and ninth colours.

## Sources and playback

Evaluate the saved `score.scd` through the project interpreter to play. `~swtStop.()` stops its owned performance. `SWT_SCORE_OSC` exports the same 40-second score for offline rendering. The arrangement uses the existing cloud voices, synthetic drums and Hanami DiffSinger recording. The added melody sample contains its chorus, stereo delay and JPverb before cutting.

The vocal model is the existing Hanami/LotteV LoveSong AI for DiffSinger Beta 2 source. Its project sample metadata carries the CC BY 4.0 attribution and generation settings. The new melody print is synthesized from the project composition. Sample provenance and its reproduction recipe are in `samples/footwork-dub/cloud-motif-wet.json`.

`render.py all --project <main-checkout> --work <new-take-directory>` freezes the sources and samples, compiles, renders, runs private-server lifecycle checks, and measures the resulting WAV. Use the project's Python environment with NumPy and SciPy. Its `prepare`, `capture`, `lifecycle` and `finish` stages can also run separately. This sketch uses its dedicated harness because the shared preview adapter does not yet expose this arrangement.

## Iteration notes

The first diagnostic print lost its reverb return because equal-time events placed the output mixer before the effect. Separate creation timestamps corrected this. The final arrangement also gives its effects and master distinct creation times. The second pass restored the early first-word articulation. The third pass raises master gain from 2.836737142 to 4.0, approximately 3 dB, for a listening level close to the approved cloud passage.

The delivered take is `tracks/same-way-home/renders/footwork-dub-v3/preview.wav`. Its frozen inputs, original logs, private-server checks and measurements remain together in that take directory. The compact verification record beside this README points to that evidence. Musical fit awaits the user's listening response.
