(
~swhReflectionVoice = SynthDef(\swhReflectionVoice, {
    |out = 0, grainBus = 32, freq = 440, amp = 0.05, pan = 0, decay = 1.1, color = 0.45, send = 0.30|
    var pitch = freq.clip(110, 1800), shade = color.clip(0, 1);
    var length = decay.clip(0.30, 4), hit = Impulse.ar(0);
    // A rounded fingertip press with a little nail against the wire. Its length
    // follows the period so the upper register still has a clean fundamental.
    var contact = (1.1 / pitch).clip(0.001, 0.007);
    var finger = EnvGen.ar(Env([0, 1, 0], [contact * 0.38, contact * 0.62], [1, -2]));
    var nail = BPF.ar(finger, 2000 + (shade * 2200), 0.75) * (0.20 + (shade * 0.52));
    var wire = DWGPluckedStiff.ar(pitch, 0.65, 1, 0.23 - (shade * 0.12),
        0.8 / length, 24 - (shade * 11), finger + nail, 0.1, 1.6 + (shade * 3.0));
    var soundboard = BPF.ar(wire, 510, 0.60) * 0.24 + (BPF.ar(wire, 1050, 0.80) * 0.12);
    // A short bell-like colour at the front wears away before the string does.
    var tine = Mix(Ringz.ar(hit, pitch * [2.004, 3.03, 4.18],
        [0.31, 0.17, 0.078]) * [0.15, 0.08, 0.043]) * (0.34 + shade);
    var shape = EnvGen.ar(Env([0, 1, 0.68, 0.23, 0],
        [0.004, length * 0.17, length * 0.65, length * 0.82], [-2, -1.8, -1.4, -3]), doneAction: 2);
    var string = LPF.ar(LeakDC.ar((wire * 0.59) + soundboard + tine), 3200 + (shade * 2700));
    var pickup = HPF.ar(string, 100).tanh * shape * amp;
    Out.ar(out, Pan2.ar(pickup, pan.clip(-1, 1)));
    Out.ar(grainBus, pickup * send.clip(0, 1));
});

~swhReflectionDelay = SynthDef(\swhReflectionDelay, { |in = 32, out = 0, beatSec = 0.384615, level = 0.58|
    var beat = beatSec.clip(0.18, 0.85);
    var history = LocalBuf(SampleRate.ir * 2, 1).clear;
    var frames = BufFrames.kr(history);
    var head = Phasor.ar(0, 1, 0, frames);
    var input = HPF.ar(In.ar(in, 1), 230);
    var strands;
    BufWr.ar(input, history, head, loop: 1);
    // Two staggered trains of Hann-windowed grains. Each reads a different
    // age of the same pluck, with a slow drift of the read position.
    strands = [
        [0.75, 0.21, 0.47, 1.002, -0.56, 0.84],
        [1.375, 0.29, 0.59, 0.997, 0.59, 0.50]
    ].collect { |tap, i|
        var trigger = Impulse.ar((beat * tap[1]).reciprocal, i * 0.37);
        var drift = SinOsc.kr([0.81, 0.63][i], i * 1.3) * [0.014, 0.022][i];
        var offset = ((beat * tap[0]) + drift) * SampleRate.ir;
        var position = ((head - offset) / frames).wrap(0, 1);
        GrainBuf.ar(2, trigger, beat * tap[2], history, tap[3], position, 4,
            tap[4], -1, 8) * tap[5]
    };
    Out.ar(out, LPF.ar(Mix(strands), 3300) * level);
});
)
