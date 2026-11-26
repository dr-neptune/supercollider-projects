// Let the last backbeat of bar 48 ring into the bowed breakdown.
(
var root = thisProcess.nowExecutingPath.dirname.dirname;
var strings = (root +/+ "parts/full-song-snare-strings.scd").load;
(root +/+ "parts/player.scd").load.value(root, (
    beatsPerBar: 4,
    breakBars: (0..87),
    gestures: "parts/full-song-voices.scd",
    breaks: "parts/full-song-breaks.scd",
    drumReturn: strings[\effect],
    mixCues: strings[\cues]
));
)
