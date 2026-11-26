// Same Way Home — two low pickups under the approved First Minute Lift opening.
// Evaluate for bars 9–20. SWE_START_BAR, SWE_BARS and SWE_SCORE_OSC select/export a passage.
(
var directory = thisProcess.nowExecutingPath.dirname;
var oldStart = "SWE_START_BAR".getenv, oldBars = "SWE_BARS".getenv;
var previousFinish = ~swhEditFinishScore, beatSec = 60/156;
// Edit range (beats), starting and ending MIDI notes, level. The second
// pickup leaves three quarters of a beat clear before the strings accelerate.
var pickups = [[33.5, 36, 48, 50, 0.088], [48.5, 55.25, 50, 53, 0.125]];
var voice = SynthDef(\swhUnderlift, {
    |out = 0, fromHz = 146.832, toHz = 174.614, amp = 0.1, duration = 2.6,
    skip = 0, heard = 2.6|
    var clock = Line.ar(0, heard, heard, doneAction: 2), age = clock + skip;
    var fraction = (age / duration).clip(0, 1);
    var bend = ((fraction - 0.26) / 0.38).clip(0, 1);
    // Integrated smoothstep. Starting a passage midway through the slur
    // resumes both the pitch curve and the oscillator at the right age.
    var travel = (duration * 0.38 * bend.cubed * (1 - (bend * 0.5)))
        + (age - (duration * 0.64)).max(0);
    var phase = 2pi * ((fromHz * age) + ((toHz - fromHz) * travel));
    var swell = (fraction * pi).sin.max(0).pow(1.45);
    var center = phase.sin * 0.84 + ((2 * phase).sin * 0.28)
        + ((3 * phase + 0.27).sin * (0.12 + (0.15 * swell)));
    var air = (4 * phase + [-0.24, 0.24] + ((age * 3.8).sin * 0.14)).sin * (0.09 * swell);
    var warm = RLPF.ar(HPF.ar(((center + air) * 1.3).tanh, 106), 280 + (swell * 365), 0.86);
    var edge = (clock / 0.018).clip(0, 1) * ((heard - clock) / 0.024).clip(0, 1);
    OffsetOut.ar(out, warm * swell * amp * edge * 0.64)
});
var addPickups = { |score, start, bars, bus, group, allocate|
    var first = start * 4, end = first + (bars * 4), rows = List.new;
    if("SWN_LAYER".getenv != "lead") {
        pickups.do { |cue|
            var enter = first.max(cue[0]), leave = end.min(cue[1]);
            if(leave > enter) {
                rows.add([0.12 + ((enter-first) * beatSec), [\s_new, voice.name, allocate.(), 1, group,
                    \out, 0, \fromHz, cue[2].midicps, \toHz, cue[3].midicps, \amp, cue[4],
                    \duration, (cue[1]-cue[0]) * beatSec, \skip, (enter-cue[0]) * beatSec,
                    \heard, (leave-enter) * beatSec]])
            }
        };
        if(rows.notEmpty) { score.score = score.score ++ [[0, [\d_recv, voice.asBytes]]] ++ rows.asArray }
    }
};
{
    ~swhEditFinishScore = { |score, start, bars, bus, group, allocate|
        previousFinish.tryPerform(\value, score, start, bars, bus, group, allocate);
        addPickups.(score, start, bars, bus, group, allocate)
    };
    "SWE_START_BAR".setenv(oldStart ? "9");
    "SWE_BARS".setenv(oldBars ? if(oldStart.isNil, { "12" }, { (111 - oldStart.asInteger).asString }));
    (directory.dirname +/+ "first-minute-lift/score.scd").load
}.protect {
    ~swhEditFinishScore = previousFinish;
    "SWE_START_BAR".setenv(oldStart); "SWE_BARS".setenv(oldBars)
};
)
