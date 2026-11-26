// Approved cloud-pass-v5 voices, shared by the complete cloud arrangement.
(
~swfDefinitions = [
    SynthDef(\swfLead, { |out, sendBus, freq = 440, hold = 1.5, amp = 0.15,
        pan = 0, color = 0, wet = 0.9, cutoff = 6200, attack = 0.015, release = 1.8|
        var body = EnvGen.kr(Env([0, 1, 0.80, 0.74, 0],
            [attack, 0.28, (hold - attack - 0.28).max(0.01), release], [-3, -3, 0, -2]), doneAction: 2);
        var bloom = EnvGen.kr(Env([1.4, 0.65, 0.45], [0.4, hold + release], -2));
        var detune = SinOsc.kr([0.17, 0.21], [0, 1.3]).range(0.9985, 1.0015);
        var carrier = SinOsc.ar(freq * detune);
        var modulation = 1 + (SinOsc.ar(freq * 2.001) * bloom * 0.22);
        var round = VarSaw.ar(freq * detune, [0, 0.2], 0.46) * 0.15;
        var tone = RLPF.ar(carrier * modulation + round,
            (freq * (4 + bloom) + 900).clip(900, cutoff), 0.68);
        var signal = HPF.ar((tone * 1.2).tanh / 1.2, 180) * body * amp;
        var chorus = DelayC.ar(signal.reverse, 0.05,
            SinOsc.kr([0.19, 0.15], [0, pi]).range(0.016, 0.025));
        signal = Balance2.ar(signal[0], signal[1], pan);
        Out.ar(out, (signal * 0.58) + (chorus * 0.20));
        Out.ar(sendBus, (signal + (chorus * 0.5)) * wet);
    }),
    SynthDef(\swfBass, { |out, freq = 73.416, amp = 0, level = 1, velocity = 1,
        t_hit = 0, glide = 0.065|
        var hz = Lag.kr(freq, glide);
        var expression = LagUD.kr(amp * level * velocity, 0.018, 1.1);
        var breath = EnvGen.kr(Env.perc(0.015, 2.8, 1, -2), t_hit);
        var fundamental = SinOsc.ar(hz) * 0.82;
        var harmonics = (LFTri.ar(hz * 2, 1) * 0.26) + (VarSaw.ar(hz, 0, 0.35) * 0.10);
        var rounded = RLPF.ar(harmonics, 340 + (breath * 530), 0.75);
        var sound = LeakDC.ar(LPF.ar(((fundamental + rounded) * 1.55).tanh * 0.70, 1900), 0.9995);
        var stereo = Pan2.ar(sound * expression);
        var upper = HPF.ar(Pan2.ar(rounded * expression), 180);
        var halo = DelayC.ar(upper, 0.06,
            SinOsc.kr([0.11, 0.14], [0, pi]).range(0.021, 0.030));
        Out.ar(out, stereo);
        Out.ar(out + 2, (upper + (halo * 0.7)) * 0.48);
    }),
    SynthDef(\swfSpace, { |in, sidechain, out, wet = 0.78, echo = 0.32,
        width = 0.95, gate = 1|
        var source = LPF.ar(HPF.ar(In.ar(in, 2), 180), 6500);
        var activity = Amplitude.kr(Mix(HPF.ar(In.ar(sidechain, 2), 300)) * 0.5, 0.02, 0.3);
        var duck = LagUD.kr((1 / (1 + (activity * 2.5))).clip(0.72, 1), 0.025, 0.5);
        var chorus = DelayC.ar(source.reverse, 0.06,
            SinOsc.kr([0.12, 0.16], [0, pi]).range(0.019, 0.033));
        var echoes = LPF.ar(CombC.ar(source.reverse + (chorus * 0.2), 1,
            (60 / 116) * [0.75, 1.25], [4.2, 5.1]), 4600);
        var room = JPverb.ar(DelayC.ar(source + (chorus * 0.4) + (echoes * 0.16), 0.06, 0.024),
            8.5, 0.36, 1.9, earlyDiff: 0.8, modDepth: 0.3, modFreq: 0.22,
            low: 0.22, mid: 1, high: 0.65);
        var shine = PitchShift.ar(HPF.ar(room, 1200), 0.18, 2) * 0.06;
        var wash = LPF.ar(HPF.ar(room * 1.45 + shine, 240), 6200);
        var signal = ((wash * Lag.kr(wet, 0.5)) + (echoes * Lag.kr(echo, 0.5))
            + (chorus * 0.25)) * duck;
        var center = Mix(signal) * 0.5, sides = (signal[0] - signal[1]) * 0.5 * width;
        var fade = EnvGen.kr(Env.asr(0.02, 1, 10, -3), gate, doneAction: 2);
        Out.ar(out, [center + sides, center - sides] * fade);
    })
];
)
