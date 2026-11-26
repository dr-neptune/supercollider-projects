// Half Light — listening test for the space around the two electric strings.
// Evaluate for bars 69–82. SWE_START_BAR and SWE_BARS override the passage.
// Use SWH_ROOM_PRINT=1 only for a four-channel offline export of dry mix / room.
(
var directory = thisProcess.nowExecutingPath.dirname;
var oldStart = "SWE_START_BAR".getenv, oldBars = "SWE_BARS".getenv;
{
    "SWE_START_BAR".setenv(oldStart ? "69"); "SWE_BARS".setenv(oldBars ? "14");
    (directory.dirname +/+ "half-light-bridge/extended.scd").load;
}.protect {
    "SWE_START_BAR".setenv(oldStart); "SWE_BARS".setenv(oldBars)
};
)
