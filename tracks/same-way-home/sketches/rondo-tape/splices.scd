// Cut lengths are eighth notes at 156. Each strip on the stereo reel is one second.
(
var beatSec = 60/156;
var returns = [[27.5, 0], [47, 0], [51.5, 1], [74, 2]];
var lengths = [2, 2, 2, 3];
var voice = SynthDef(\swhRondoPiece, {
    |bus, bufnum, slot, head, speed = 1, endSpeed = 1, stroke = 0.384615,
    skip = 0, audible = 0.384615, depth = 0.86, body = 0.70, repeat = 0,
    tapeGain = 1|
    var dry = In.ar(bus, 2);
    var clock = Line.ar(0, audible, audible, doneAction: 2);
    var e = clock + skip;
    var read = { |age|
        var travel = (speed * age) + ((endSpeed - speed) * age.squared / (2 * stroke));
        var wow = (age * (2pi * 4.7)).sin * 0.00046;
        var position = slot + (head + travel + wow).clip(0, 0.995);
        BufRd.ar(2, bufnum, position * BufSampleRate.kr(bufnum), loop: 0, interpolation: 4)
    };
    var lastEighth = (e - (stroke * (2/3))).max(0);
    var answer = (lastEighth / 0.009).clip(0, 1) * repeat;
    var tape = (read.(e) * (1 - answer)) + (read.(lastEighth) * answer);
    var tail = ((stroke - e) / (stroke * (1 - body))).clip(0, 1);
    var edge = (clock / 0.008).clip(0, 1) * ((audible - clock) / 0.012).clip(0, 1);
    var warm = LPF.ar((tape * 2.0).tanh * 0.53, 6600) * tapeGain * tail.sqrt;
    // During the splice the recorded strip takes over the output. The dry
    // performance continues underneath and is waiting on the other side.
    ReplaceOut.ar(bus, dry + ((warm - dry) * (depth * edge)))
});
var perform = { |first, end, clockStart, bus, group, bufnum, allocate, tapeGain = 1|
    var rows = List.new;
    returns.do { |cue|
        var beat = cue[0], variation = cue[1];
        lengths.do { |eighths, i|
            var next = beat + (eighths/2), a = beat.max(first), b = next.min(end);
            var head = [0.0, 0.01, 0.0, 0.0][i];
            var speed = [1.00, 1.04, 1.00, 1.02][i];
            var endSpeed = [0.98, 0.97, 1.0, 0.72][i];
            var body = [0.56, 0.63, 0.52, 0.91][i];
            var repeat = if(i == 3, 0.29, 0);
            // The second lap backspins the long beat. When the refrain returns
            // after the held F, let the rim and chord come through on a slower reel.
            if(variation == 1 and: { i == 3 }) {
                head = 0.77; speed = -0.97; endSpeed = -0.65; repeat = 0.38
            };
            if(variation == 2 and: { i >= 2 }) {
                speed = if(i == 2, 0.87, 0.94); endSpeed = if(i == 2, 0.87, 0.81)
            };
            if(b > a) {
                rows.add([clockStart + ((a-first) * beatSec),
                    [\s_new, voice.name, allocate.(), 1, group,
                        \bus, bus, \bufnum, bufnum, \slot, i, \head, head,
                        \speed, speed, \endSpeed, endSpeed, \stroke, (next-beat) * beatSec,
                        \skip, (a-beat) * beatSec, \audible, (b-a) * beatSec,
                        \depth, [0.92, 0.84, 0.90, 0.82][i], \body, body,
                        \repeat, repeat, \tapeGain, tapeGain]])
            };
            beat = next
        }
    };
    rows.asArray
};
(voice: voice, perform: perform)
)
