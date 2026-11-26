// Same Way Home — Short Return. Evaluate this file to play the complete 102-bar cut.
// SWE_START_BAR is one-based in this edit. SWE_BARS selects a passage;
// SWE_SCORE_OSC exports the same score used by the live player.
(
var directory = thisProcess.nowExecutingPath.dirname;
var cuts = [[42,46], [50,52], [56,58]]; // Old edit bars, zero-based, exclusive end.
var length = 110 - cuts.sum { |gap| gap[1] - gap[0] }, barSeconds = 4 * 60/156;
var export = "SWE_SCORE_OSC".getenv, oldStart = "SWE_START_BAR".getenv, oldBars = "SWE_BARS".getenv;
var savedSetup = ~swhEditSetupOnly, originalScore, originalPlay, compact, play;
var first = (oldStart ? "1").asInteger - 1, count = (oldBars ? (length-first).asString).asInteger;
var check = { |start, bars|
    if(start != start.asInteger or: { bars != bars.asInteger or: { start < 0
        or: { bars < 1 or: { start + bars > length } } } }) {
        Error("Choose whole bars within Short Return's 102 bars").throw
    }
};
// A passage beginning at a join starts on the incoming chord. A passage
// ending there keeps the outgoing phrase's own release.
var sourceBar = { |bar, endpoint|
    var pos = bar;
    cuts.do { |gap|
        if((pos > gap[0]) or: { (pos == gap[0]) and: { endpoint.not } }) {
            pos = pos + (gap[1] - gap[0])
        }
    };
    pos
};
check.(first, count);
{
    ~swhEditSetupOnly = true;
    "SWE_SCORE_OSC".unsetenv; "SWE_START_BAR".setenv("1"); "SWE_BARS".setenv("110");
    (directory.dirname +/+ "close-wide/score.scd").load;
    originalScore = ~swhReflectionScore; originalPlay = ~swhReflectionPlay
}.protect {
    ~swhEditSetupOnly = savedSetup; "SWE_SCORE_OSC".setenv(export);
    "SWE_START_BAR".setenv(oldStart); "SWE_BARS".setenv(oldBars)
};
compact = { |start = 0, bars, bus = 16, group = 1000, createGroup = true, nextID|
    var left, right, gaps, result, shorten;
    bars = bars ? (length-start); check.(start,bars);
    left = sourceBar.(start,false); right = sourceBar.(start+bars,true);
    // Build the source passage first: the string placement, grain entrances,
    // bridge room and other automation all use the original edit's timestamps.
    result = originalScore.(left, right-left, bus, group, createGroup, nextID);
    gaps = cuts.select { |g| g[0] >= left and: { g[1] <= right } }.collect { |g|
        g.collect { |bar| 0.12 + ((bar-left) * barSeconds) }
    };
    if(gaps.notEmpty) {
        shorten = { |time|
            time - gaps.sum { |g| (time-g[0]).clip(0, g[1]-g[0]) }
        };
        result.score = result.score.reject { |row|
            gaps.any { |g| (row[0] >= (g[0]-0.000001)) and: { row[0] < (g[1]-0.000001) } }
        }.collect { |row|
            var time = row[0], cmd = row[1], newTime = shorten.(time);
            if(cmd[0] == \s_new and: { cmd[1] == \swrPad }) {
                var hold = cmd.indexOf(\hold) + 1, sustain = time + cmd[cmd.indexOf(\attack)+1];
                var duration = shorten.(sustain + cmd[hold]) - shorten.(sustain);
                // Keep the half-beat overlap of the outgoing voicing at each new chord.
                if((duration - cmd[hold]).abs > 0.000001) {
                    cmd = cmd.copy; cmd[hold] = duration.max(0.01)
                }
            };
            [newTime, cmd]
        };
        result.sort
    };
    result
};
play = { |start = 0, bars|
    bars = bars ? (length-start); check.(start,bars);
    originalPlay.(start,bars)
};
~swhReflectionScore = compact; ~swhReflectionPlay = play; ~swhEditPlay = play;
if(export.notNil) {
    var score = compact.(first,count);
    score.write(export, TempoClock.new(1));
    ["SWE_EXPORTED", \shortReturn, first + 1, count, score.endTime].postln; 0.exit
} { if((savedSetup ? false).not) { play.(first,count) } };
)
