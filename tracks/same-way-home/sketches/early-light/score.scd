// Same Way Home — opening echo of the high C. Evaluate for bars 1–10.
// SWE_START_BAR, SWE_BARS and SWE_SCORE_OSC work as in the complete cut.
(
var directory = thisProcess.nowExecutingPath.dirname;
var previousLead = ~swhReflectionArrange;
var oldStart = "SWE_START_BAR".getenv, oldBars = "SWE_BARS".getenv;
var openingEcho = { |notes|
    var crest = notes.detect { |note| note[\beat] == 520 and: { note[\pitch] == 84 } };
    var echo;
    if(crest.isNil) { Error("Missing held C6 at the second crossing").throw };
    echo = crest.copy;
    // The lower hand has just sounded C5. Its answer opens the otherwise empty sixth bar.
    echo[\beat] = 76;
    echo[\strength] = crest[\strength] * 0.62;
    echo[\decay] = 3.15;
    notes ++ [echo]
};
{
    ~swhReflectionArrange = openingEcho;
    "SWE_START_BAR".setenv(oldStart ? "1"); "SWE_BARS".setenv(oldBars ? "10");
    (directory.dirname +/+ "half-light-bridge/extended.scd").load;
}.protect {
    ~swhReflectionArrange = previousLead;
    "SWE_START_BAR".setenv(oldStart); "SWE_BARS".setenv(oldBars)
};
)
