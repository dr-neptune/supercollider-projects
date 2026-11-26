# Same Way Home — bowed lamp

This instrumental draft uses the 160-bar Lamp Reply arrangement at 156 BPM. The user approved the short Carnatic-inspired flourishes and asked for a sparse full-song treatment. They also requested an expressive instrument in place of the vocals and a clearer musical direction.

The new instrument pairs an inharmonic strike with a pressure-controlled bowed string and a resonant body. Different attacks, pitch scoops, releases and delayed vibrato give the calls their shape. Short strikes take over the old chopped-syllable positions. The instrument uses the project’s pinned SuperCollider and SC3 Plugins. The piano and existing electronic kit retain their project credits.

The early A–E calls leave a gap. At **1:34**, a held D completes the phrase in the close encounter. The low A–E–D answer reappears in the bass at **2:03**. One longer melody begins at **3:05**, then climbs through C–D–E to a sustained F at **3:20**. The farewell reduces the figure to E and A over the continuing walk. Selected cloud synth and piano answers remain in the spaces between the lead phrases.

Eight short drum turns end in bars 30, 42, 56, 82, 84, 88, 104 and 130. The three approved fills in bars 82, 84 and 88 carry over their exact event controls. The five new placements use the same five- and seven-part figures. I scaled the early turns more gently and placed the strongest new turn before the high F. Together the flourish windows cover 9.2 of 640 beats.

The bowed instrument, incomplete calls, sustained arrival and extra fill placements are composition choices for this listening draft. The short encounter and complete song are rendered in `tracks/same-way-home/renders/bowed-lamp-encounter-v1/` and `tracks/same-way-home/renders/bowed-lamp-full-v1/`. Each run keeps its frozen inputs, score, compiler and server logs, and audio checks.

Use the project Python environment to run `render.py --project <main-checkout> --work <new-take-directory>`. The optional `--start-bar` and `--bars` settings render a passage. The SuperCollider entry exports with `SWJ_SCORE_OSC`. This entry is for offline audition.
