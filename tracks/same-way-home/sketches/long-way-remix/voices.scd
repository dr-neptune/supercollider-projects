// Same Way Home — Long Way remix. Definitions only, with no server side effects.
// Hold is seconds. Vocal/grain holds include edge fades; other notes add release.
(
~swrDefinitions = [
    SynthDef(\swrLead, { |out = 0, sendBus = 2, freq = 220, hold = 0.5,
        amp = 0.18, pan = 0, color = 0, wet = 0.18, cutoff = 6500, release = 0.65, attack = 0.008|
        var decay = (hold * 0.55).clip(0.04, 0.32);
        var envelope = EnvGen.kr(Env([0, 1, 0.64, 0.58, 0],
            [attack, decay, (hold - decay - attack).max(0.01), release],
            [-3, -3, -1, -4]), doneAction: 2);
        var movement = EnvGen.kr(Env([2.5, 0.76, 0.43],
            [0.19, hold + release], [-3, -2]));
        var depth = ((movement / 2.5) * 0.30 + 0.42) * (1 - (color.clip(0, 1) * 0.28));
        var carrier = SinOsc.ar(freq * [0.9985, 1.0015]);
        var lowerSidebands = carrier * (1 + (SinOsc.ar(freq * 1.501) * depth));
        var upperSidebands = carrier * (1 + (SinOsc.ar(freq * 3.001) * depth * 0.55));
        var analog = VarSaw.ar(freq * [0.997, 1.003], [0, 0.3], 0.48) * 0.16;
        var body = SinOsc.ar(freq) * 0.12;
        var filter = (freq * (movement * 2.5 + 3) + 550).clip(500, cutoff);
        var signal = RLPF.ar((lowerSidebands * 0.60) + (upperSidebands * 0.23)
            + analog + body, filter, 0.62);
        signal = HPF.ar(LeakDC.ar((signal * 1.3).tanh / 1.3), 130);
        signal = Balance2.ar(signal[0], signal[1], pan) * envelope * amp;
        Out.ar(out, signal);
        Out.ar(sendBus, signal * wet);
    }),

    SynthDef(\swrPiano, { |out = 0, sendBus = 2, buf = 0, freq = 587.3295358,
        hold = 0.75, amp = 0.12, pan = 0, wet = 0.18|
        var rate = freq / 587.3295358;
        var raw = PlayBuf.ar(2, buf, BufRateScale.kr(buf) * rate);
        var envelope = EnvGen.kr(Env.linen(0.003, hold.max(0.01), 0.24,
            curve: -4), doneAction: 2);
        // This fixed calibration follows the existing sample's measured .235607 peak.
        var signal = LPF.ar(HPF.ar(LeakDC.ar(raw * 3.055936), 110), 6800);
        signal = Balance2.ar(signal[0], signal[1], pan) * envelope * amp;
        Out.ar(out, signal);
        Out.ar(sendBus, signal * wet);
    }),

    SynthDef(\swrPad, { |out = 0, freq = 220, hold = 3, amp = 0.04, pan = 0,
        attack = 0.9, release = 3|
        var breathing = SinOsc.kr([0.11, 0.137], [0.4, 2.1]);
        var slowDetune = SinOsc.kr([0.071, 0.083], [0, 1.5]) * 0.0008;
        var fundamental = SinOsc.ar(freq * ([0.9985, 1.0015] + slowDetune)) * 0.56;
        var rounded = LFTri.ar(freq * ([1.001, 0.999] + slowDetune), [0.2, 0.6]) * 0.27;
        var overtones = SinOsc.ar(freq * [2.001, 1.999], breathing * 0.16) * 0.10
            + (SinOsc.ar(freq * [3.002, 2.998]) * 0.025);
        var envelope = EnvGen.kr(Env([0, 1, 0.80, 0],
            [attack.max(0.01), hold.max(0.01), release.max(0.02)], [2, -1, -4]), doneAction: 2);
        var signal = LPF.ar(HPF.ar(fundamental + rounded + overtones, 180),
            1500 + ((breathing + 1) * 650));
        signal = signal * breathing.range(0.87, 1);
        Out.ar(out, Balance2.ar(signal[0], signal[1], pan) * envelope * amp);
    }),

    SynthDef(\swrVocal, { |out = 0, buf = 0, position = 0, rate = 1, hold = 4,
        amp = 0.58, pan = 0, attack = 0.025, release = 0.25|
        var start = position.clip(0, BufDur.kr(buf)) * BufSampleRate.kr(buf);
        var raw = PlayBuf.ar(2, buf, BufRateScale.kr(buf) * rate, startPos: start);
        var body = LPF.ar(HPF.ar(LeakDC.ar(raw), 160), 6400);
        var hiss = Amplitude.kr(HPF.ar(body, 4400).sum * 0.5, 0.004, 0.12);
        var deEss = (0.035 / (hiss + 0.001)).clip(0.48, 1);
        var smooth = LPF.ar(body, 4400) + (HPF.ar(body, 4400) * deEss);
        var entrance = attack.min(hold * 0.25).max(0.001);
        var exit = release.min(hold * 0.4).max(0.002);
        var envelope = EnvGen.kr(Env.linen(entrance,
            (hold - entrance - exit).max(0.001), exit, curve: -3), doneAction: 2);
        var signal = (smooth * 1.35).tanh / 1.35;
        Out.ar(out, Balance2.ar(signal[0], signal[1], pan) * envelope * amp);
    }),

    SynthDef(\swrGrain, { |out = 0, buf = 0, position = 0, sourceMidi = 62,
        freq = 293.6647679, hold = 2, amp = 0.07, pan = 0, seed = 7301|
        var duration = BufDur.kr(buf).max(0.01);
        var phase = seed.mod(97) * 0.064;
        var drift = Line.kr(0, (hold * 0.08).min(0.32), hold.max(0.01));
        var movement = SinOsc.kr(0.31, phase) * 0.014;
        var pointer = ((position + drift + movement).clip(0.08, duration - 0.08)) / duration;
        var ratio = freq / sourceMidi.midicps;
        var grains = Warp1.ar(2, buf, pointer, ratio, 0.14, -1, 8, 0, 4);
        var entrance = (hold * 0.17).clip(0.04, 0.25);
        var exit = (hold * 0.24).clip(0.06, 0.50);
        var envelope = EnvGen.kr(Env.linen(entrance,
            (hold - entrance - exit).max(0.01), exit, curve: -3), doneAction: 2);
        var signal = LPF.ar(HPF.ar(LeakDC.ar(grains), 240), 4500);
        signal = (signal * 1.7).tanh / 1.7;
        Out.ar(out, Balance2.ar(signal[0], signal[1], pan) * envelope * amp);
    }),

    SynthDef(\swrToneSpace, { |in = 0, sidechain = 2, out = 0,
        wet = 0.25, echo = 0.18, width = 0.75, gate = 1, amp = 1, pan = 0|
        var source = LPF.ar(HPF.ar(In.ar(in, 2), 280), 4800);
        var activity = Amplitude.kr(Mix(In.ar(sidechain, 2)) * 0.5, 0.005, 0.18);
        var duck = LagUD.kr((1 / (1 + (activity * 10))).clip(0.35, 1), 0.012, 0.32);
        var delayTimes = (60 / 116) * [0.75, 1.25];
        var repeats = LPF.ar(CombC.ar(source.reverse, 1,
            delayTimes, [2.5, 3.2]), 2900);
        var chorus = DelayC.ar(source.reverse, 0.05,
            SinOsc.kr([0.13, 0.17], [0, pi]).range(0.014, 0.022));
        var room = JPverb.ar(DelayC.ar(source + (chorus * 0.25)
            + (repeats * 0.12), 0.05, 0.027), 5, 0.57, 1.6,
            earlyDiff: 0.72, modDepth: 0.16, modFreq: 0.23,
            low: 0.2, mid: 1, high: 0.35);
        var signal = LPF.ar(HPF.ar(room, 320), 4700) * Lag.kr(wet, 0.3)
            + (repeats * Lag.kr(echo, 0.2));
        var center = (signal[0] + signal[1]) * 0.5;
        var sides = (signal[0] - signal[1]) * 0.5 * width.clip(0, 1.2);
        var envelope = EnvGen.kr(Env.asr(0.01, 1, 8, -4), gate, doneAction: 2);
        signal = [center + sides, center - sides] * duck * envelope * amp;
        Out.ar(out, Balance2.ar(signal[0], signal[1], pan));
    }),

    SynthDef(\swrVocalSpace, { |in = 0, out = 0, wet = 0.7, gate = 1, amp = 1, pan = 0|
        var raw = In.ar(in, 2);
        var source = LPF.ar(HPF.ar((raw * 1.5).tanh / 1.5, 180), 4700);
        var activity = Amplitude.kr(Mix(source) * 0.5, 0.006, 0.22);
        var duck = LagUD.kr((1 / (1 + (activity * 7))).clip(0.48, 1), 0.018, 0.45);
        var double = PitchShift.ar(source.reverse, 0.16, [0.996, 1.004], 0, 0.008);
        var width = DelayC.ar(double, 0.06,
            SinOsc.kr([0.13, 0.17], [0, pi]).range(0.025, 0.035));
        var repeats = LPF.ar(CombC.ar(source.reverse + (width * 0.35), 1,
            (60 / 116) * [0.75, 1.25], [4.5, 6]), 2500) * 0.35;
        var room = JPverb.ar(DelayC.ar(source + (width * 0.4) + repeats, 0.1, 0.032),
            9, 0.5, 2, modDepth: 0.22, modFreq: 0.23,
            low: 0.18, mid: 1, high: 0.34);
        var cloud = LPF.ar(HPF.ar(room, 290), 4200);
        var returns = ((width * 0.22) + repeats + (cloud * 1.25)) * duck;
        var signal = LeakDC.ar((source * 0.30) + (returns * Lag.kr(wet, 0.3)));
        var envelope = EnvGen.kr(Env.asr(0.01, 1, 10, -4), gate, doneAction: 2);
        Out.ar(out, Balance2.ar(signal[0], signal[1], pan) * envelope * amp);
    }),

    SynthDef(\swrDrumSpace, { |in = 0, sendIn = 2, out = 0, amp = 1, pan = 0|
        var dry = LPF.ar(HPF.ar(In.ar(in, 2), 30), 11200);
        var rounded = (dry * 1.45).tanh / 1.45;
        var glue = Compander.ar(rounded, Mix(rounded) * 0.5, 0.19, 1, 0.83, 0.009, 0.12);
        var source = LPF.ar(HPF.ar(In.ar(sendIn, 2), 550), 4300);
        var early = AllpassC.ar(source, 0.035, [0.009, 0.014], 0.055);
        var repeat = LPF.ar(DelayC.ar(source.reverse, 0.3,
            (60 / 116) * [0.25, 0.375]), 2900);
        var signal = glue + (early * 0.12) + (repeat * 0.07);
        Out.ar(out, Balance2.ar(signal[0], signal[1], pan) * amp);
    }),

    SynthDef(\swrMaster, { |in = 0, out = 0, gain = 1, gate = 1,
        release = 10, amp = 1, pan = 0|
        var raw = HPF.ar(LeakDC.ar(In.ar(in, 2)), 25);
        var center = (raw[0] + raw[1]) * 0.5;
        var sides = HPF.ar((raw[0] - raw[1]) * 0.5, 150);
        var signal = [center + sides, center - sides];
        var control = Amplitude.ar(Mix(signal) * 0.5, 0.01, 0.15);
        var envelope = EnvGen.kr(Env.asr(0.012, 1, release, -4), gate, doneAction: 2);
        signal = Compander.ar(signal, control, 0.38, 1, 0.86, 0.012, 0.18);
        signal = Limiter.ar(signal * gain * amp, 0.89, 0.01) * envelope;
        Out.ar(out, Balance2.ar(signal[0], signal[1], pan));
    })
];
)
