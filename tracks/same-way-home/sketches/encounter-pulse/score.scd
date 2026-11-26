// Same Way Home — a measured run into the held A. Evaluate the saved file for bars 59–68.
// The Suspended Strings entry also supplies SWS_SCORE_OSC, SWS_START_BAR and SWS_BARS.
(
var directory = thisProcess.nowExecutingPath.dirname, saved = ~swhReflectionArrange;
var arrange = (directory +/+ "phrase.scd").load;
{
    ~swhReflectionArrange = arrange;
    (directory.dirname +/+ "suspended-strings/score.scd").load;
}.protect { ~swhReflectionArrange = saved };
)
