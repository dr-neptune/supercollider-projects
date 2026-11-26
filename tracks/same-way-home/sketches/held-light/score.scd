// Same Way Home — Held Light. Evaluate to hear bars 23–32 of the short cut.
// SWE_SCORE_OSC exports the same passage. SWE_START_BAR and SWE_BARS can override it.
(
var directory = thisProcess.nowExecutingPath.dirname;
var oldStart = "SWE_START_BAR".getenv, oldCount = "SWE_BARS".getenv;
var oldVersion = "SWE_VERSION".getenv;
{
    "SWE_START_BAR".setenv(oldStart ? "23"); "SWE_BARS".setenv(oldCount ? "10");
    "SWE_VERSION".setenv("short");
    (directory.dirname +/+ "crossing-lines-edit/score.scd").load;
}.protect {
    "SWE_START_BAR".setenv(oldStart); "SWE_BARS".setenv(oldCount); "SWE_VERSION".setenv(oldVersion)
};
)
