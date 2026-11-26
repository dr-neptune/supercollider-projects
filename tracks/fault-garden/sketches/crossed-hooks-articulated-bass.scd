// Fault Garden: Crossed Hooks with articulated bass. Evaluate to play.
// FG_SCORE_OSC exports the timed score for an offline render.
(
var root = thisProcess.nowExecutingPath.dirname.dirname;
(root +/+ "parts/player.scd").load.value(root, (
    beatsPerBar: 4,
    breakBars: (0..7) ++ [4, 5, 6, 7],
    gestures: "parts/crossed-hooks-articulated-voices.scd",
    breaks: "parts/held-chorus-breaks.scd"
));
)
