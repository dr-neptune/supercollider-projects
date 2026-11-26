// Same Way Home — bring the opening pickup close and open both sides on its answer.
// Evaluate to play bars 1–17 with the approved low swells. SWE_START_BAR,
// SWE_BARS and SWE_SCORE_OSC select/export a passage as in First Minute Lift.
(
var directory = thisProcess.nowExecutingPath.dirname, sec = 60/156;
var oldStart = "SWE_START_BAR".getenv, oldBars = "SWE_BARS".getenv;
var previousMix = ~swhEditPostMix;
// Edit beat and MIDI pitch of the two opening gestures, before the repeating figure.
var call = [[1,72], [1.625,77], [2.125,74]];
var answer = [[4.75,69], [5.25,64], [5.625,67]];
var room = SynthDef(\swhWideAnswer, { |in, out, life = 3.5|
    var pair = In.ar(in, 2), mid = (pair[0] + pair[1]) * 0.5;
    var originalSide = (pair[0] - pair[1]) * 0.5;
    var upper = HPF.ar(LPF.ar(mid, 3900), 225);
    var left = DelayC.ar(upper, 0.030, 0.0092 + SinOsc.kr(0.51, 0.2, 0.00034));
    var right = DelayC.ar(upper, 0.030, 0.0148 + SinOsc.kr(0.43, 1.4, 0.00048));
    var reflections = (left - right) * 0.54;
    var bloom = EnvGen.ar(Env([0, 0, 1], [0.024, 0.11], [0, -1.2]));
    var side = originalSide + (bloom * (reflections + (DelayC.ar(reflections, 0.05, 0.031) * 0.21)));
    Line.kr(0, 1, life, doneAction: 2);
    // The unshifted attack stays in the middle. Only the filtered reflections
    // widen; they cancel in a mono fold and the existing grain send keeps its phrasing.
    Out.ar(out, [mid + side, mid - side])
});
var shape = { |score, start, bars, bus, group, allocate|
    var first = start * 4, answerTimes = List.new, rows, pickupBus = bus + 8;
    if(first <= answer.last[0]) {
        rows = score.score.collect { |row|
            var cmd = row[1], adjusted;
            if(cmd[0] == \s_new and: { cmd[1] == \swhReflectionVoice }) {
                var at = (first + ((row[0] - 0.12) / sec)).round(0.000001);
                var pitch = cmd[cmd.indexOf(\freq) + 1].cpsmidi.round.asInteger;
                var matches = { |n| n[0] == at and: { n[1] == pitch } };
                if(call.any(matches)) {
                    var pan = cmd.indexOf(\pan) + 1, amp = cmd.indexOf(\amp) + 1;
                    var send = cmd.indexOf(\send) + 1;
                    adjusted = cmd.copy;
                    adjusted[amp] = cmd[amp] * (cmd[pan] * pi/4).cos;
                    adjusted[pan] = 0;
                    adjusted[send] = cmd[send] * 0.16
                };
                if(answer.any(matches)) {
                    adjusted = cmd.copy; adjusted[cmd.indexOf(\out) + 1] = pickupBus;
                    answerTimes.add(row[0])
                }
            };
            if(adjusted.isNil, { row }, { [row[0], adjusted] })
        };
        if(answerTimes.notEmpty) {
            var setup = answerTimes.minItem - 0.024;
            // The empty bridge-room bus is available here; relinquish it as
            // soon as this three-note answer and its short reflections have rung out.
            rows = rows ++ [[0, [\d_recv, room.asBytes]],
                [setup, [\s_new, room.name, allocate.(), 0, group, \in, pickupBus, \out, bus,
                    \life, answerTimes.maxItem - setup + 3.0]]]
        };
        score.score = rows
    }
};
{
    ~swhEditPostMix = { |score, start, bars, bus, group, allocate|
        previousMix.tryPerform(\value, score, start, bars, bus, group, allocate);
        shape.(score, start, bars, bus, group, allocate)
    };
    "SWE_START_BAR".setenv(oldStart ? "1");
    "SWE_BARS".setenv(oldBars ? if(oldStart.isNil, { "17" }, { (111 - oldStart.asInteger).asString }));
    (directory.dirname +/+ "underlift/score.scd").load
}.protect {
    ~swhEditPostMix = previousMix;
    "SWE_START_BAR".setenv(oldStart); "SWE_BARS".setenv(oldBars)
};
)
