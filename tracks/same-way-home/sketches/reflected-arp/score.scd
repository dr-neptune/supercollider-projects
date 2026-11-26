// Same Way Home • reflected arpeggios. Evaluate the saved file to play the full arrangement.
(
var directory = thisProcess.nowExecutingPath.dirname;
var previousSetup = ~swiSetupOnly, backing, original, inheritedScore, notes;
var beatSeconds, makeScore, exportPath = "SWN_SCORE_OSC".getenv;
var first = ("SWN_START_BAR".getenv ? "1").asInteger - 1;
var bars = ("SWN_BARS".getenv ? "160").asInteger;
var layer = ("SWN_LAYER".getenv ? "mix").asSymbol;
var leadLevel = 0.075, grainLevel = 0.62;
var require = { |condition, message| if(condition.not) { Error(message).throw } };

~swiSetupOnly = true;
{ (directory.dirname +/+ "lamp-return/score.scd").load }.protect { ~swiSetupOnly = previousSetup };
(directory.dirname +/+ "lamp-instrument/flourishes.scd").load;
(directory +/+ "voices.scd").load;
(directory +/+ "phrases.scd").load;
// A listening sketch can revoice a passage before the performance captures its notes.
if(~swhReflectionArrange.notNil) {
    ~swhReflectionNotes = ~swhReflectionArrange.(~swhReflectionNotes);
};
notes = ~swhReflectionNotes;
original = ~swiAllEvents;
inheritedScore = ~swiMakeScore;
beatSeconds = 60 / ~swiBpm;
require.([\mix, \backing, \lead].includes(layer), "SWN_LAYER must be mix, backing or lead");
backing = ~swhAddFlourishes.(original).select { |event|
    [\pad, \bass, \kick, \snare, \hat, \ghost].includes(event[\kind])
};
if(~swhReflectionBackingArrange.notNil) {
    backing = ~swhReflectionBackingArrange.(backing);
};
require.(notes.size > 0 and: { notes.every { |note|
    note[\beat].inclusivelyBetween(0, 640) and: { note[\beat] < 640 }
    and: { note[\decay] > 0 } and: { note[\strength].inclusivelyBetween(0, 1) }
    and: { note[\send].inclusivelyBetween(0, 1) }
} }, "Invalid reflection notes");

makeScore = { |start = 0, count = 160, bus = 16, group = 1000, createGroup = true, nextID, initialMixBar|
    var serial = 10000, allocate = nextID ?? { { serial = serial + 1; serial } };
    var begin = start * 4, end = (start + count) * 4, grainBus = bus + 14;
    var inheritedEvents = ~swiAllEvents, score, rows, voiceReturn, voiceID;
    {
        ~swiAllEvents = if(layer == \lead, { [] }, { backing });
        score = inheritedScore.(start, count, bus, group, createGroup, allocate, nil, initialMixBar);
    }.protect { ~swiAllEvents = inheritedEvents };
    voiceReturn = score.score.detect { |row| row[1][0] == \s_new and: { row[1][1] == \swiVocalSpace } };
    voiceID = voiceReturn[1][2];
    rows = score.score.reject { |row|
        var cmd = row[1];
        [\b_allocRead, \b_free].includes(cmd[0])
        or: { cmd[0] == \s_new and: { cmd[1] == \swiVocalSpace } }
        or: { cmd[0] == \n_set and: { cmd[1] == voiceID } }
    }.as(List);
    if(layer != \backing) {
        [~swhReflectionVoice, ~swhReflectionDelay].do { |def| rows.add([0, [\d_recv, def.asBytes]]) };
        // Notes enter at the head. The grain reader follows them, before the original mix effects.
        rows.add([0.038, [\s_new, \swhReflectionDelay, allocate.(), 1, group,
            \in, grainBus, \out, bus, \beatSec, beatSeconds, \level, grainLevel]]);
        notes.do { |note|
            var at = note[\beat];
            if(at >= begin and: { at < end }) {
                rows.add([0.12 + ((at - begin) * beatSeconds), [\s_new, \swhReflectionVoice,
                    allocate.(), 0, group, \out, bus, \grainBus, grainBus,
                    \freq, note[\pitch].midicps, \amp, leadLevel * note[\strength],
                    \pan, note[\pan], \color, note[\color], \decay, note[\decay], \send, note[\send]]]);
            };
        };
    };
    score.score = rows.asArray;
    score.sort;
    score
};
~swhReflectionScore = makeScore;
if(exportPath.notNil) {
    var score = makeScore.(first, bars);
    score.write(exportPath, TempoClock.new(1));
    ["SWN_EXPORTED", first + 1, bars, layer, score.endTime].postln;
    0.exit;
} {
    (directory +/+ "play.scd").load;
    if("SWN_SETUP_ONLY".getenv != "1") { ~swhReflectionPlay.(first, bars) };
};
)
