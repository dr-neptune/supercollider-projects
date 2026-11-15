// The hand plays the stereo harp. Only the marked notes carry a second breath.
(
~lbReworkHarpDefs = [
    SynthDef(\lbPetalHarp, { |out=20, buf=100, rootHz=519.8853, midi=72, amp=0.13,
        pan=0, bloom=0, hold=1.6, bowBuf=3, cycleA=1, cycleB=2|
        var freq = midi.midicps, ratio = freq / rootHz.max(1);
        var depth = bloom.clip(0, 1), held = hold.max(0.05);
        var release = 0.9 + (held * 0.21), rise = 0.62, onset = 0.12;
        var raw = PlayBuf.ar(2, buf, BufRateScale.kr(buf) * ratio);
        var wood = LPF.ar(HPF.ar(LeakDC.ar(raw), 82), 5250);
        var attack = EnvGen.ar(Env([0, 1], [0.003], -3));
        var opening = EnvGen.kr(Env([0, 0, 1], [onset, rise], [0, \sine]));
        var pluck = Balance2.ar(wood[0], wood[1], pan) * attack * 3;

        // Both vowel cycles speak at the string's pitch. Opening the mouth
        // brings in AA; the slight change of colour has its own time contour.
        var phase = Phasor.ar(0, freq * SampleDur.ir, 0, 1);
        var uw = BufRd.ar(1, cycleA, phase * BufFrames.kr(cycleA), 1, 4);
        var aa = BufRd.ar(1, cycleB, (phase + 0.17).wrap(0, 1) * BufFrames.kr(cycleB), 1, 4);
        var mouth = EnvGen.kr(Env([0.06, 0.06, 0.46, 0.23], [0.24, 0.76, held * 0.66], \sine));
        var vowel = LPF.ar((uw * (1 - mouth)) + (aa * mouth), (freq * 1.35) + 880 + (mouth * 620));
        var bow = PlayBuf.ar(1, bowBuf, BufRateScale.kr(bowBuf) * (freq / 130.808230907031), loop: 1);
        var hair = LPF.ar(HPF.ar(LeakDC.ar(bow), 105), (900 + (freq * 1.15)).min(2450));
        var sustain = EnvGen.ar(Env([0, 0, 1, 0.89, 0], [onset, rise, held, release], [0, \sine, -1, -3.4]));
        var tone = (vowel * 0.90) + (hair * (0.82 - (opening * 0.38)));
        var breath = Pan2.ar(tone, pan) * sustain * depth.pow(1.3);
        var duration = (BufDur.kr(buf) / ratio).max(onset + rise + held + release);
        var life = EnvGen.kr(Env([1, 1, 0], [duration, 0.012]), doneAction: 2);

        Out.ar(out, ((pluck * (1 - (opening * depth * 0.91))) + breath) * amp * life);
    }),

    SynthDef(\lbPetalHalo, { |out=20, buf=100, rootHz=519.8853, midi=72, amp=0.085, pan=0|
        var freq = midi.midicps, root = rootHz.max(1), ratio = freq / root;
        // Three Hann windows overlap. Spacing by whole pitch cycles keeps the
        // string in tune as the windows revisit successively later decay.
        var grainSeconds = (freq * 0.13).round.max(1) * 3 / freq;
        var cycle = Phasor.ar(0, SampleDur.ir / grainSeconds, 0, 1);
        var scan = Line.ar(0, 0.34, 3.8);
        var sampleRate = BufSampleRate.kr(buf);
        var grains = Mix.fill(3, { |i|
            var phase = (cycle + (i / 3)).wrap(0, 1);
            var later = Latch.ar(scan, HPZ1.ar(phase).neg);
            var start = ((0.19 + (i * 0.031) + later) * root).round / root;
            var frame = (start + (phase * grainSeconds * ratio)) * sampleRate;
            var window = (phase * pi).sin.squared;
            BufRd.ar(2, buf, frame, 0, 4) * window;
        }) * (2/3);
        var colour = LPF.ar(HPF.ar(LeakDC.ar(grains), 170), (760 + (freq * 1.45)).min(2900));
        var shape = EnvGen.ar(Env([0, 1, 0.88, 0], [0.55, 0.95, 2.3], [\sine, \sine, -3.4]), doneAction: 2);

        Out.ar(out, Balance2.ar(colour[0], colour[1], pan) * shape * amp * 6);
    })
];
)
