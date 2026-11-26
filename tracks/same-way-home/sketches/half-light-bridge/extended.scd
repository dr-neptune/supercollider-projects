// Same Way Home — sixteen-bar Half Light bridge with the approved string room.
// Evaluate for the complete 110 bars. The room fades before the footwork returns.
// SWE_START_BAR and SWE_BARS select a passage; SWE_SCORE_OSC exports it.
(
var directory = thisProcess.nowExecutingPath.dirname;
var edit = directory.dirname +/+ "crossing-lines-edit";
var short = (edit +/+ "map.scd").load[\short], spans = List.new, suspension = 118;
var originalLead = (directory +/+ "melody.scd").load, originalBacking = (directory +/+ "backing.scd").load;
var answer = (directory +/+ "answer.scd").load;
var withRoom = (directory.dirname +/+ "string-room/routing.scd").load;
var savedLead = ~swhReflectionArrange, savedBacking = ~swhReflectionBackingArrange;
var savedSpans = ~swhEditSpans, savedFinish = ~swhEditFinishScore, savedVersion = "SWE_VERSION".getenv;

// Source bars 40–47 are free in the short cut. Play the new answer there, then
// return to the original C suspension. The third value carries the bridge's mix.
short.do { |pair|
    if(pair[0] < suspension and: { suspension < pair[1] }) {
        spans.add([pair[0], suspension]); spans.add([40, 48, suspension]); spans.add([suspension, pair[1]])
    } { spans.add(pair) }
};
{
    ~swhEditSpans = spans.asArray;
    ~swhReflectionArrange = { |notes|
        var melody = answer[\melody].(originalLead.(notes));
        if(savedLead.isNil, { melody }, { savedLead.(melody) })
    };
    ~swhReflectionBackingArrange = { |events| answer[\backing].(originalBacking.(events)) };
    ~swhEditFinishScore = { |score, start, bars, bus, group, allocate|
        withRoom.(score, start, bars, bus, group, allocate);
        savedFinish.tryPerform(\value, score, start, bars, bus, group, allocate)
    };
    "SWE_VERSION".setenv("short");
    (edit +/+ "score.scd").load;
}.protect {
    ~swhEditSpans = savedSpans; ~swhEditFinishScore = savedFinish; ~swhReflectionArrange = savedLead;
    ~swhReflectionBackingArrange = savedBacking; "SWE_VERSION".setenv(savedVersion)
};
)
