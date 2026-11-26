// Apply the final-bar harmony variation to the accepted bass arrangement.
(
var parts = thisProcess.nowExecutingPath.dirname;
var voices = (parts +/+ "crossed-hooks-articulated-voices.scd").load;
(parts +/+ "crossed-hooks-minor-turn.scd").load.value(voices)
)
