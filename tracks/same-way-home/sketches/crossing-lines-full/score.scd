// Same Way Home — Crossing Lines. Evaluate to play all 160 bars at 156 BPM.
// SWS_SCORE_OSC exports the score. SWS_START_BAR and SWS_BARS select a passage.
(
var directory = thisProcess.nowExecutingPath.dirname;
var start = "SWS_START_BAR".getenv, count = "SWS_BARS".getenv;
var saved = ~swhReflectionArrange;
var pulse = (directory +/+ "pulse.scd").load;
var encounter = (directory.dirname +/+ "encounter-pulse/phrase.scd").load;
var peaks = (directory +/+ "peaks.scd").load;

{
    // The original encounter is a ten-bar audition. Override its defaults for the album form.
    "SWS_START_BAR".setenv(start ? "1");
    "SWS_BARS".setenv(count ? (161 - (start ? "1").asInteger).asString);
    ~swhReflectionArrange = { |original|
        var notes = peaks.(encounter.(pulse.(original)));
        if(saved.isNil, { notes }, { saved.(notes) })
    };
    (directory.dirname +/+ "suspended-strings/score.scd").load;
}.protect {
    ~swhReflectionArrange = saved;
    "SWS_START_BAR".setenv(start); "SWS_BARS".setenv(count);
};
)
