// Fault Garden: Held Chorus, eight bars in 4/4. Evaluate to play.
// FG_SCORE_OSC exports the timed score for an offline render.
(
var root = thisProcess.nowExecutingPath.dirname.dirname;
(root +/+ "parts/player.scd").load.value(root, (
    beatsPerBar: 4,
    gestures: "parts/held-chorus-voices.scd",
    breaks: "parts/held-chorus-breaks.scd"
));
)
