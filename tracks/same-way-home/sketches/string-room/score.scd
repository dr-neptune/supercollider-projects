// Half Light — listening test for the space around the two electric strings.
// Evaluate for bars 69–82. SWE_START_BAR and SWE_BARS override the passage.
// Use SWH_ROOM_PRINT=1 only for a four-channel offline export of dry mix / room.
(
var directory = thisProcess.nowExecutingPath.dirname, room = (directory +/+ "room.scd").load;
var oldFinish = ~swhEditFinishScore, oldStart = "SWE_START_BAR".getenv, oldBars = "SWE_BARS".getenv;
var split = "SWE_SCORE_OSC".getenv.notNil and: { "SWH_ROOM_PRINT".getenv == "1" };
var withRoom = { |score, startBar, bars, bus, group, allocate|
    var first = startBar * 4, end = first + (bars * 4), beatSec = 60/156;
    var enter = first.max(256), leave = end.min(320);
    var startTime = 0.12 + ((enter - first) * beatSec), endTime = 0.12 + ((leave - first) * beatSec);
    var setupTime = startTime - 0.012, roomBus = bus + 8, changed = false;
    var fadeEnd = 0.12 + ((end.min(319.25) - first) * beatSec);
    var span = fadeEnd - setupTime, fadeTime = span.min(0.86);
    if(enter < leave and: { span > 0 }) {
        var rows = score.score.collect { |row|
            var cmd = row[1];
            if(row[0] >= (startTime - 0.000001) and: { row[0] < (endTime - 0.000001)
                and: { cmd[0] == \s_new and: { cmd[1] == \swhReflectionVoice } } }) {
                var routed = cmd.copy;
                // The instrumental edit leaves the stereo vocal bus free. Take the actual
                // pickup signal from here; its existing grain send keeps its own route.
                routed[routed.indexOf(\out) + 1] = roomBus;
                changed = true;
                [row[0], routed]
            } { row }
        };
        if(changed) {
            score.score = rows ++ [
                [0, [\d_recv, room.asBytes]],
                [setupTime, [\s_new, room.name, allocate.(), 0, group,
                    \in, roomBus, \out, bus, \roomOut, if(split, 2, 0),
                    \wetFor, span - fadeTime, \fadeTime, fadeTime]]
            ]
        }
    }
};
{
    ~swhEditFinishScore = withRoom;
    "SWE_START_BAR".setenv(oldStart ? "69"); "SWE_BARS".setenv(oldBars ? "14");
    (directory.dirname +/+ "half-light-bridge/extended.scd").load;
}.protect {
    ~swhEditFinishScore = oldFinish;
    "SWE_START_BAR".setenv(oldStart); "SWE_BARS".setenv(oldBars)
};
)
