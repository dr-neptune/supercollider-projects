// Same Way Home — tape refrain audition, bars 5–21. Use SWE_START_BAR,
// SWE_BARS or SWE_SCORE_OSC as for the First Minute Lift arrangement.
(
var directory = thisProcess.nowExecutingPath.dirname;
var splice = (directory +/+ "splices.scd").load;
var reel = directory.dirname.dirname +/+ "samples/rondo-tape/splice-reel.wav";
var previousMix = ~swhEditPostMix, previousChannels = ~swhReflectionBusChannels;
var oldStart = "SWE_START_BAR".getenv, oldBars = "SWE_BARS".getenv;
var output = SynthDef(\swhRondoOutput, { |in, out| Out.ar(out, In.ar(in, 2)) });
var addTape = { |score, start, bars, bus, group, allocate|
    var mixBus = bus + 16, first = start * 4, end = first + (bars * 4);
    var grainGroup = allocate.(), tapeGroup = allocate.(), buf = 1;
    // The reel was cut from the +1.2 dB master. Put its amplitude back on
    // the live score's pre-mastering scale so both sides of a splice match.
    var pieces = splice[\perform].(first, end, 0.12, mixBus, tapeGroup, buf, allocate, (-1.2).dbamp);
    if(pieces.notEmpty and: { ("SWN_LAYER".getenv ? "mix") == "mix" }) {
        var rows = score.score.collect { |row|
            var cmd = row[1], routed;
            if(cmd[0] == \s_new and: { [\swiMaster, \swhGlimpseGrain].includes(cmd[1])
                and: { cmd[cmd.indexOf(\out) + 1] == 0 } }) {
                routed = cmd.copy; routed[routed.indexOf(\out) + 1] = mixBus;
                if(cmd[1] == \swhGlimpseGrain) { routed[4] = grainGroup };
                [row[0], routed]
            } { row }
        };
        if(File.exists(reel).not) { Error("Missing four-strip tape reel: " ++ reel).throw };
        score.score = rows ++ [
            [0, [\b_allocRead, buf, reel]],
            [0, [\d_recv, splice[\voice].asBytes]],
            [0, [\d_recv, output.asBytes]],
            [0.080, [\g_new, grainGroup, 1, group]],
            [0.082, [\g_new, tapeGroup, 1, group]],
            [0.084, [\s_new, output.name, allocate.(), 1, group, \in, mixBus, \out, 0]],
            [score.score.collect { |row| row[0] }.maxItem - 0.3, [\b_free, buf]]
        ] ++ pieces
    }
};
if(splice.isNil) { Error("Tape splice arrangement could not be loaded").throw };
{
    ~swhReflectionBusChannels = 18;
    ~swhEditPostMix = { |score, start, bars, bus, group, allocate|
        previousMix.tryPerform(\value, score, start, bars, bus, group, allocate);
        addTape.(score, start, bars, bus, group, allocate)
    };
    "SWE_START_BAR".setenv(oldStart ? "5");
    "SWE_BARS".setenv(oldBars ? if(oldStart.isNil, { "17" }, { (111 - oldStart.asInteger).asString }));
    (directory.dirname +/+ "first-minute-lift/score.scd").load
}.protect {
    ~swhReflectionBusChannels = previousChannels; ~swhEditPostMix = previousMix;
    "SWE_START_BAR".setenv(oldStart); "SWE_BARS".setenv(oldBars)
};
)
