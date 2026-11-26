// Fault Garden: 88 bars in 4/4. Evaluate to play.
// FG_SCORE_OSC exports the timed score for an offline render.
(
var root = thisProcess.nowExecutingPath.dirname;
var strings = (root +/+ "parts/full-song-snare-strings.scd").load;
var harmonic = (root +/+ "parts/full-song-bass-reflection.scd").load;
(root +/+ "parts/player.scd").load.value(root, (
    beatsPerBar: 4,
    breakBars: (0..87),
    gestures: "parts/full-song-voices.scd",
    breaks: "parts/full-song-breaks.scd",
    drumReturn: strings[\effect],
    voiceReturn: harmonic[\effect],
    mixCues: strings[\cues] ++ harmonic[\cues],
    roomPrint: (
        source: "samples/stairwell/snare-stairwell.wav",
        hits: (root +/+ "parts/full-song-stairwell.scd").load
    )
));
)
