// Same Way Home — Half Light. Evaluate to play the full short cut with its bridge.
// Short-cut bars 65–72. SWE_SCORE_OSC, SWE_START_BAR and SWE_BARS select offline passages.
(
var directory = thisProcess.nowExecutingPath.dirname;
var oldLead = ~swhReflectionArrange, oldBacking = ~swhReflectionBackingArrange;
var oldVersion = "SWE_VERSION".getenv;
var lead = (directory +/+ "melody.scd").load, backing = (directory +/+ "backing.scd").load;
{
    ~swhReflectionArrange = lead;
    ~swhReflectionBackingArrange = backing;
    "SWE_VERSION".setenv("short");
    (directory.dirname +/+ "crossing-lines-edit/score.scd").load;
}.protect {
    ~swhReflectionArrange = oldLead; ~swhReflectionBackingArrange = oldBacking;
    "SWE_VERSION".setenv(oldVersion);
};
)
