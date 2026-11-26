// Same Way Home — structural edit. Evaluate to play the short cut.
// SWE_VERSION=album selects the album form. SWE_START_BAR is one-based.
// SWE_SCORE_OSC exports the selected version or a passage chosen with SWE_BARS.
(
var directory = thisProcess.nowExecutingPath.dirname;
var maps = (directory +/+ "map.scd").load;
var version = ("SWE_VERSION".getenv ? "short").asSymbol;
var spans = ~swhEditSpans ? maps[version], length, first, count;
var savedSetup = ~swsSetupOnly, savedExport = "SWS_SCORE_OSC".getenv;
var savedBacking = ~swhReflectionBackingArrange;
var finishScore = ~swhEditFinishScore, postMix = ~swhEditPostMix;
var output = "SWE_SCORE_OSC".getenv, sourceScore, sourcePlay, barSeconds = 4 * 60 / 156;
var checkRange, clipSpans, assemble, play;

if(spans.isNil or: { spans.isEmpty }) { Error("Choose SWE_VERSION=short or album").throw };
spans.do { |pair|
    if([2,3].includes(pair.size).not or: { pair[0] != pair[0].asInteger or: { pair[1] != pair[1].asInteger
        or: { pair[0] < 0 or: { pair[1] > 160 or: { pair[0] >= pair[1] } } } } }) {
        Error("Invalid source span in crossing-lines-edit/map.scd").throw
    };
    if(pair.size == 3 and: { pair[2] != pair[2].asInteger or: { pair[2].inclusivelyBetween(0,159).not } }) {
        Error("Invalid mix position for inserted phrase").throw
    };
};
length = spans.sum { |pair| pair[1] - pair[0] };
first = ("SWE_START_BAR".getenv ? "1").asInteger - 1;
count = ("SWE_BARS".getenv ? (length - first).asString).asInteger;
checkRange = { |start, bars|
    if(start != start.asInteger or: { bars != bars.asInteger or: {
        start < 0 or: { bars < 1 or: { (start + bars) > length } } } }) {
        Error("Choose whole bars within this edit's " ++ length ++ " bars").throw
    }
};
checkRange.(first, count);
{
    if(version == \short) {
        var firstCrossing = (directory +/+ "first-crossing.scd").load;
        var secondCrossing = (directory +/+ "second-crossing.scd").load;
        ~swhReflectionBackingArrange = { |events|
            var harmonized = secondCrossing.(firstCrossing.(events));
            if(savedBacking.isNil, { harmonized }, { savedBacking.(harmonized) })
        }
    };
    ~swsSetupOnly = true; "SWS_SCORE_OSC".unsetenv;
    (directory.dirname +/+ "crossing-lines-full/score.scd").load;
}.protect {
    ~swhReflectionBackingArrange = savedBacking;
    ~swsSetupOnly = savedSetup; "SWS_SCORE_OSC".setenv(savedExport)
};
sourceScore = ~swhReflectionScore;
sourcePlay = ~swhReflectionPlay;

clipSpans = { |start, bars|
    var cursor = 0, runs = List.new;
    spans.do { |pair|
        var next = cursor + (pair[1] - pair[0]);
        var left = cursor.max(start), right = next.min(start + bars);
        if(right > left) {
            var a = pair[0] + (left - cursor), b = pair[0] + (right - cursor);
            if(runs.notEmpty and: { runs.last[1] == a and: { runs.last[2] == pair[2] } }) {
                runs.last[1] = b
            } { runs.add([a,b,pair[2]]) }
        };
        cursor = next
    };
    runs
};

assemble = { |start = 0, bars, bus = 16, group = 1000, createGroup = true, nextID|
    var serial = 10000, allocate = nextID ?? { { serial = serial + 1; serial } };
    var rows = List.new, elapsedBars = 0, lastingNodes = Dictionary.new, segments, performance;
    // Reuse the bass, stereo returns, grain delay and master for the entire edit.
    // At a jump only their automation changes; delay history stays in the same buffer.
    var resetKeys = (swfBass: [\amp], swiPadBus: [\level,\focus], swiToneSpace: [\focus],
        swtDub: [\level,\feedback,\cutoff], swiMaster: [\focus]);
    bars = bars ? (length - start);
    checkRange.(start,bars); segments = clipSpans.(start,bars);
    segments.do { |pair, index|
        var spanBars = pair[1] - pair[0], startTime = elapsedBars * barSeconds;
        var musicEnd = 0.12 + (spanBars * barSeconds), idMap = Dictionary.new;
        var last = index == (segments.size - 1), freshChord;
        // An inserted phrase uses the mix at the split. Keep that mix live through both joins.
        var sameMix = index > 0 and: { pair[2].notNil or: { segments[index-1][2] == pair[0] } };
        var source = sourceScore.(pair[0], spanBars, bus, group, createGroup and: { index == 0 }, allocate, pair[2]);
        freshChord = ~swiChordSpans.any { |chord| chord[\beat] == (pair[0] * 4) };
        source.score.do { |row|
            var time = row[0], cmd = row[1], op = cmd[0], keep = true;
            if(time < 0.11999) {
                keep = index == 0;
                if(op == \s_new) {
                    var name = cmd[1], sourceId = cmd[2], keys = resetKeys[name] ? [];
                    if(index == 0) { lastingNodes[name] = sourceId };
                    idMap[sourceId] = lastingNodes[name];
                    if(index > 0 and: { sameMix.not and: { keys.notEmpty } }) {
                        var update = List[\n_set,lastingNodes[name]];
                        keys.do { |key| update.add(key); update.add(cmd[cmd.indexOf(key) + 1]) };
                        rows.add([startTime + 0.118, update.asArray])
                    }
                }
            } {
                if(op == \n_set) {
                    cmd = cmd.copy; cmd[1] = idMap[cmd[1]] ? cmd[1]
                };
                // A source passage carries a clipped bass stop and master fade.
                // Only the last segment owns these and the final group release.
                if(time >= (musicEnd - 0.000001)) { keep = last };
                if(op == \s_new and: { cmd[1] == \swrPad }) {
                    var hold = cmd[cmd.indexOf(\hold)+1], attack = cmd[cmd.indexOf(\attack)+1];
                    // An outgoing chord has half a beat of overlap in its source.
                    // Do not re-attack that discarded chord at a fresh incoming downbeat.
                    if(index > 0 and: { freshChord and: { time < 0.120001 and: { hold <= 0.010001 } } }) {
                        keep = false
                    };
                    // On the previous side of the splice, let the outgoing voicing
                    // ring briefly into the new pad attack, keeping the shared reverb alive.
                    if(last.not and: { ((time + hold + attack) - musicEnd).abs < 0.01 }) {
                        var r = cmd.indexOf(\release)+1;
                        cmd = cmd.copy; cmd[r] = cmd[r].min(1.1)
                    }
                }
            };
            if(keep) { rows.add([time + startTime, cmd]) }
        };
        elapsedBars = elapsedBars + spanBars
    };
    performance = Score.new; performance.score = rows.asArray;
    if(finishScore.notNil) { finishScore.(performance, start, bars, bus, group, allocate) };
    postMix.tryPerform(\value, performance, start, bars, bus, group, allocate);
    performance.sort;
    performance
};
play = { |start = 0, bars|
    bars = bars ? (length - start); checkRange.(start,bars);
    sourcePlay.(start,bars)
};
~swhReflectionScore = assemble; ~swhReflectionPlay = play; ~swhEditPlay = play;
if(output.notNil) {
    var score = assemble.(first,count);
    score.write(output, TempoClock.new(1));
    ["SWE_EXPORTED", version, first + 1, count, score.endTime].postln; 0.exit
} { if((~swhEditSetupOnly ? false).not) { play.(first,count) } };
)
