// Same Way Home — the crowded encounter. Evaluate for bars 59–68.
// The Suspended Strings entry supplies SWS_SCORE_OSC, SWS_START_BAR and SWS_BARS.
(
var directory = thisProcess.nowExecutingPath.dirname, saved = ~swhReflectionArrange;
var measured = (directory.dirname +/+ "encounter-pulse/phrase.scd").load;
var addLine = (directory +/+ "line.scd").load;
{
    ~swhReflectionArrange = { |original| addLine.(measured.(original)) };
    (directory.dirname +/+ "suspended-strings/score.scd").load;
}.protect { ~swhReflectionArrange = saved };
)
