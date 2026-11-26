// Fault Garden: original eight-bar outline in 7/4. Evaluate to play.
// FG_SCORE_OSC exports the timed score for an offline render.
(
var root = thisProcess.nowExecutingPath.dirname.dirname;
(root +/+ "parts/player.scd").load.value(root, (
    beatsPerBar: 7,
    gestures: "parts/gestures.scd",
    breaks: "parts/breaks.scd"
));
)
