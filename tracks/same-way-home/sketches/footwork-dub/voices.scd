// Sample edges stay soft while their placements carry the fast rhythm.
(
~swtDefinitions = [
    SynthDef(\swtSlice, { |out = 0, sendBus = 2, buf = 0, position = 0,
        rate = 1, hold = 0.2, amp = 0.4, pan = 0, wet = 0.3, cutoff = 7000|
        var source = PlayBuf.ar(2, buf, BufRateScale.kr(buf) * rate,
            startPos: position.max(0) * BufSampleRate.kr(buf));
        var entrance = hold.min(0.008) * 0.5;
        var release = (hold * 0.24).clip(0.008, 0.07);
        var envelope = EnvGen.kr(Env.linen(entrance,
            (hold - entrance - release).max(0.001), release, curve: -3), doneAction: 2);
        var signal = LPF.ar(HPF.ar(LeakDC.ar(source), 180), cutoff);
        signal = Balance2.ar(signal[0], signal[1], pan) * envelope * amp;
        Out.ar(out, signal * 0.72);
        Out.ar(sendBus, signal * wet);
    }),

    SynthDef(\swtDub, { |in = 0, out = 0, level = 0.32,
        feedback = 0.62, cutoff = 3700|
        var source = HPF.ar(In.ar(in, 2), 240);
        var returned = LocalIn.ar(2);
        var loop = source + (returned.reverse * Lag.kr(feedback.clip(0, 0.82), 0.12));
        var times = ((60 / 156) * [0.75, 1.5]) - ControlDur.ir;
        var delayed = DelayC.ar(LPF.ar(loop, Lag.kr(cutoff.clip(900, 6500), 0.3)), 1, times);
        var diffuse = AllpassC.ar(delayed.reverse, 0.03, [0.011, 0.019], 0.17);
        LocalOut.ar(HPF.ar((delayed * 1.12).tanh / 1.12, 220));
        Out.ar(out, ((delayed * 0.85) + (diffuse * 0.15)) * Lag.kr(level, 0.08));
    })
];
)
