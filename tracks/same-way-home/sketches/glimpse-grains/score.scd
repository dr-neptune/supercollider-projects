// Same Way Home — grains of the opening electric string. Evaluate for the full cut.
// SWE_START_BAR and SWE_BARS select a passage. SWE_SCORE_OSC exports it.
// SWE_GRAIN_PRINT=1 exports the grains on outputs 3–4 for an aligned comparison.
(
var directory = thisProcess.nowExecutingPath.dirname;
var sample = directory.dirname.dirname +/+ "samples/grains/opening-c6.wav";
var grains = (directory +/+ "phrases.scd").load;
var voice = SynthDef(\swhGlimpseGrain, {
    |out = 0, bufnum = 0, center = 0.45, rate = 1, dur = 0.16, pan = 0, amp = 0.09|
    var sound = TGrains.ar(2, Impulse.ar(0), bufnum, rate, center, dur, pan, amp, 4);
    var shade = XLine.kr(4300, 2500, dur);
    var pickup = LPF.ar(HPF.ar(sound, 160), shade);
    var reflected = DelayC.ar(pickup.reverse, 0.06, [0.033, 0.052]);
    Line.kr(0, 1, dur + 0.07, doneAction: 2);
    OffsetOut.ar(out, pickup + (reflected * 0.19))
});
var previousFinish = ~swhEditFinishScore, oldBars = "SWE_BARS".getenv;
var startBar = ("SWE_START_BAR".getenv ? "1").asInteger;
var split = "SWE_SCORE_OSC".getenv.notNil and: { "SWE_GRAIN_PRINT".getenv == "1" };
var addGrains = { |score, start, bars, bus, group, allocate|
    var first = start * 4, end = first + (bars * 4), rows = List.new;
    var selected = grains.select { |g| g[0] >= first and: { g[0] < end } };
    if(selected.notEmpty and: { "SWN_LAYER".getenv != "backing" }) {
        if(File.exists(sample).not) { Error("Missing opening string sample: " ++ sample).throw };
        // The instrumental cut uses no disk buffers. The live player reserves its own ID.
        rows.add([0, [\b_allocRead, 0, sample]]);
        rows.add([0, [\d_recv, voice.asBytes]]);
        selected.do { |g|
            rows.add([0.12 + ((g[0] - first) * (60/156)),
                [\s_new, voice.name, allocate.(), 1, group, \out, if(split, 2, 0),
                    \bufnum, 0, \center, g[1], \rate, g[2], \dur, g[3], \pan, g[4], \amp, g[5]]])
        };
        rows.add([score.score.collect { |row| row[0] }.maxItem - 0.3, [\b_free, 0]]);
        score.score = score.score ++ rows.asArray
    }
};
{
    ~swhEditFinishScore = { |score, start, bars, bus, group, allocate|
        previousFinish.tryPerform(\value, score, start, bars, bus, group, allocate);
        addGrains.(score, start, bars, bus, group, allocate)
    };
    "SWE_BARS".setenv(oldBars ? (111 - startBar).asString);
    (directory.dirname +/+ "early-light/score.scd").load
}.protect {
    ~swhEditFinishScore = previousFinish;
    "SWE_BARS".setenv(oldBars)
};
)
