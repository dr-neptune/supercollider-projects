// Four bars at 116 BPM. Change warpAmount to audition a different bend.
(
var warpAmount = 7, beat = 60 / 116;
var gains = [0.65, 0.962]; // Equal measured RMS for warp 0 and 7.
var steps = [0, 5.5, 10, 16, 22, 25.5, 30];
var levels = [1, 0.78, 0.84, 1, 0.78, 0.84, 0.72];
var oscPath = "BESSEL_KICK_OSC".getenv;
var angles = Array.fill(64, { |i| 2pi * i / 64 });
// Integral representation of J1(z): average cos(t - z*sin(t)) over one turn.
var curve = Signal.fill(513, { |i|
    var z = i.linlin(0, 512, -10, 10);
    angles.sum { |t| cos(t - (z * sin(t))) } / angles.size
});
var table = curve.asWavetableNoWrap.asArray;
var kick = SynthDef(\besselDemoKick, { |out = 0, warp = 0, amp = 0.6|
    var buf = LocalBuf.newFrom(table);
    // The pitch sweep and oscillator come from the Same Way Home circuit kick.
    var pitch = 48 + EnvGen.ar(Env([94, 16, 0], [0.004, 0.036], -6));
    var x = SinOsc.ar(pitch, SinOsc.ar(pitch * 1.51) * 0.18);
    var z = (3 * x) + (warp * x.cubed);
    var body = Shaper.ar(buf, (z / 10).clip2(1));
    var env = EnvGen.ar(Env.perc(0.002, 0.22, 1, -5), doneAction: 2);
    OffsetOut.ar(out, (body * env * amp) ! 2);
});
var events = Array.fill(2, { |pass|
    steps.collect { |step, i|
        [(pass * 8 * beat) + (step * beat / 4),
            [\warp, [0, warpAmount][pass], \amp, levels[i] * gains[pass]]]
    }
}).flatten(1);

if(oscPath.notNil) {
    var score = Score([[0, [\d_recv, kick.asBytes]]]);
    events.do { |event, i|
        score.add([0.03 + event[0], [\s_new, kick.name, 1000 + i, 0, 1] ++ event[1]])
    };
    score.add([0.15 + (16 * beat), [\c_set, 0, 0]]);
    score.sort.write(oscPath);
    0.exit;
} {
    ~besselKickDemo.tryPerform(\stop);
    ~besselKickDemo = Routine {
        s.bootSync;
        kick.add;
        s.sync;
        events.do { |event, i|
            s.bind { Synth(kick.name, event[1]) };
            if(i < (events.size - 1)) { (events[i + 1][0] - event[0]).wait };
        };
    }.play(SystemClock);
};
)
