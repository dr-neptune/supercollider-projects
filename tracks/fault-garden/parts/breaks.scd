(
var sourceRate = 48000;
var naturalRate = 170 / 160;
var windows, bars, slice, prepareHits;

// Positions mark the start of source transients, in seconds in the fitted WAV.
// Each window also has a default playback length and pan.
windows = (
    kick: [0.001, 0.137, 0],
    kickLow: [1.678, 0.140, 0],
    kickHat: [1.485, 0.133, 0.02],
    kickDry: [4.297, 0.132, 0],
    snare: [0.363, 0.154, -0.03],
    snareSoft: [0.919, 0.140, -0.05],
    snareHard: [1.859, 0.156, -0.03],
    snareWide: [4.857, 0.155, -0.06],
    hat: [0.177, 0.068, -0.19],
    hatOpen: [1.109, 0.117, 0.22],
    hatEdge: [0.731, 0.111, 0.13],
    hatTight: [5.613, 0.062, -0.22],
    wire: [1.913, 0.042, 0.14],
    room: [4.913, 0.076, -0.16]
);

// Rows are [beat, window, amplitude, optional rate, duration, pan, offset].
// Intact hits outline 3+2+2. Retriggers, triplets and reversed tails spill
// across those accents, with a deliberate hole in the first handoff.
bars = [
    [],
    [
        [4.88, \room, 0.31, -0.67, 0.162, -0.30],
        [5.38, \hat, 0.45, 0.86, 0.101],
        [5.75, \snareSoft, 0.62, 0.88, 0.108],
        [6.34, \kickLow, 0.66, 0.81],
        [6.63, \snareHard, 0.53, 1.03, 0.045, 0.12],
        [6.76, \wire, 0.42, 1.26, 0.025, -0.27],
        [6.89, \snareHard, 0.37, 1.51, 0.027, 0.34]
    ],
    [
        [0, \kick, 0.78], [0.36, \hatEdge, 0.47], [0.72, \kickDry, 0.50, 1.15, 0.058],
        [1.02, \snare, 0.79], [1.49, \hatTight, 0.40], [1.76, \wire, 0.42, 1.27],
        [2.19, \kickLow, 0.60, 0.94], [2.50, \hatOpen, 0.47], [2.76, \snareSoft, 0.41, 1.16, 0.044],
        [3.00, \snareHard, 0.78], [3.37, \hat, 0.43], [3.76, \kickHat, 0.57],
        [4.30, \snareSoft, 0.55, 0.98, 0.080], [4.57, \hatTight, 0.43, 1.28, 0.043],
        [4.76, \room, 0.40, -0.86, 0.080], [5, \kickLow, 0.74, 0.93],
        [5.51, \hatEdge, 0.48], [5.76, \kickDry, 0.52, 1.17, 0.072],
        [6, \snareWide, 0.79], [6.40, \wire, 0.46, 1.31, 0.036, 0.27],
        [6.58, \snare, 0.53, 1.33, 0.036, -0.17], [6.71, \snare, 0.48, 1.48, 0.035, 0.19],
        [6.84, \snare, 0.43, 1.67, 0.033, -0.31], [6.96, \hat, 0.28, 1.42, 0.022, 0.25]
    ],
    [
        [0, \kickHat, 0.78], [0.51, \hat, 0.45], [0.83, \kickDry, 0.47, 1.20, 0.055],
        [1.04, \snareHard, 0.72, 0.95], [1.55, \wire, 0.40, -1.02, 0.051, -0.31],
        [1.76, \kick, 0.56, 1.11, 0.071], [2.03, \hatOpen, 0.48], [2.52, \hatTight, 0.37, 1.44],
        [2.67, \wire, 0.43, 0.91, 0.028, 0.28], [2.84, \wire, 0.39, 1.39, 0.028, -0.31],
        [3, \kickLow, 0.77, 0.94], [3.51, \snareSoft, 0.70], [3.92, \hatEdge, 0.47, 1.19],
        [4.22, \kickDry, 0.60, 1.12], [4.50, \snare, 0.64, 1.19, 0.067],
        [4.76, \snare, 0.54, 0.95, 0.062, 0.19], [5, \snareWide, 0.81, 0.89],
        [5.50, \kickHat, 0.56], [5.75, \hatTight, 0.37], [6.13, \kickLow, 0.65, 0.98, 0.098],
        [6.46, \snareSoft, 0.58, 0.75, 0.038, -0.10], [6.58, \snareSoft, 0.54, 0.68, 0.034, 0.15],
        [6.71, \snareSoft, 0.53, 0.63, 0.032, -0.21], [6.85, \snareSoft, 0.47, 0.58, 0.031, 0.26]
    ],
    [
        [0, \kickDry, 0.77, 0.86], [0.56, \hatOpen, 0.45, 0.76, 0.136],
        [1.36, \snareWide, 0.78, 0.80, 0.193], [2.15, \kickLow, 0.66, 0.88],
        [2.47, \kickLow, 0.53, 1.12, 0.032, -0.13], [2.60, \kickLow, 0.48, 1.20, 0.029, 0.16],
        [2.75, \snare, 0.50, 1.32, 0.030, 0.30], [2.89, \snare, 0.41, 1.46, 0.026, -0.33],
        [3, \snareHard, 0.77, 0.72, 0.118],
        [6.35, \room, 0.42, -0.89, 0.143, -0.20], [6.77, \wire, 0.36, -1.05, 0.070, 0.23]
    ],
    [
        [0, \kickHat, 0.79, 0.98], [0.38, \hatEdge, 0.53], [0.75, \kickDry, 0.56, 1.16, 0.058],
        [1, \snareHard, 0.80], [1.34, \hatOpen, 0.54, 1.28, 0.079], [1.63, \wire, 0.50, 0.90, 0.052],
        [1.76, \wire, 0.48, 1.21, 0.039, -0.38], [1.89, \wire, 0.41, 1.55, 0.036, 0.35],
        [2, \kickLow, 0.68, 1.10], [2.47, \hat, 0.54], [2.73, \snareSoft, 0.54, 1.18, 0.066],
        [3, \snareWide, 0.83], [3.32, \kickHat, 0.60, 1.21, 0.079], [3.62, \hatTight, 0.49],
        [3.92, \snare, 0.68, 1.24, 0.072], [4.28, \kickDry, 0.61, 1.06, 0.069],
        [4.48, \snare, 0.59, 1.12, 0.043, -0.18], [4.65, \snare, 0.53, 1.38, 0.040, 0.22],
        [4.82, \snare, 0.48, 1.60, 0.037, -0.26], [5, \kickLow, 0.80, 0.92], [5, \hatOpen, 0.49, 0.87],
        [5.51, \kickHat, 0.54], [5.77, \hatEdge, 0.50, 1.01, 0.078],
        [6, \snareHard, 0.81, 0.90], [6.37, \wire, 0.48, -0.94, 0.076, 0.29],
        [6.62, \snareWide, 0.54, 1.42, 0.035, -0.21], [6.75, \snareWide, 0.49, 1.57, 0.034, 0.28],
        [6.88, \snareWide, 0.47, 1.72, 0.032, -0.34]
    ],
    [
        [0, \kickDry, 0.79, 0.97], [0.41, \hatTight, 0.47, 1.28], [0.68, \snareSoft, 0.53, 0.94, 0.059],
        [1, \snareWide, 0.83, 0.93], [1.48, \kickHat, 0.62, 1.17, 0.085], [1.75, \hatOpen, 0.49, 1.15],
        [2.04, \kickLow, 0.71, 0.92], [2.45, \snareHard, 0.59, 1.21, 0.050, -0.13],
        [2.62, \snareHard, 0.53, 1.45, 0.043, 0.17], [2.79, \snareHard, 0.49, 1.68, 0.034, -0.26],
        [3, \snare, 0.82], [3.41, \kick, 0.64, 0.95], [3.77, \hatEdge, 0.50],
        [4.04, \snareSoft, 0.63, 1.14, 0.067], [4.28, \kickHat, 0.58, 1.20, 0.072],
        [4.58, \room, 0.50, -0.89, 0.142, -0.36], [5, \kickLow, 0.80, 0.88],
        [5.44, \snareWide, 0.76, 0.89], [5.79, \hatTight, 0.54, 1.14, 0.064],
        [6.08, \kickDry, 0.62, 1.12, 0.076], [6.33, \snareSoft, 0.67, 1.33, 0.048, 0.10],
        [6.46, \snareSoft, 0.49, 1.16, 0.037, -0.19], [6.59, \snareSoft, 0.48, 0.98, 0.035, 0.24],
        [6.72, \snareSoft, 0.44, 0.81, 0.034, -0.27], [6.84, \snareSoft, 0.41, 0.67, 0.031, 0.34]
    ],
    [
        [0, \kickHat, 0.76, 0.86], [0.53, \hatEdge, 0.44, 0.81, 0.123],
        [1.25, \snareWide, 0.73, 0.83, 0.180], [1.89, \wire, 0.46, 1.16, 0.040, 0.28],
        [2.07, \wire, 0.38, 1.35, 0.035, -0.31], [2.24, \wire, 0.34, 1.68, 0.031, 0.34],
        [2.55, \kickDry, 0.58, 0.80, 0.152], [3, \snareHard, 0.70, 0.77, 0.144],
        [3.54, \hatTight, 0.40, 0.80, 0.079], [4.36, \room, 0.38, -0.68, 0.168, -0.22],
        [5.01, \snareSoft, 0.52, 0.69, 0.163], [5.49, \wire, 0.31, 0.76, 0.053, 0.27],
        [6.00, \kickLow, 0.63, 0.73, 0.182]
    ]
];

slice = SynthDef(\faultGardenSlice, { |out = 0, buf = 0, startFrame = 0,
    dur = 0.12, rate = 1, amp = 0.5, pan = 0|
    var raw = PlayBuf.ar(2, buf, BufRateScale.kr(buf) * rate, startPos: startFrame);
    var envelope = EnvGen.ar(Env.linen(0.0008, (dur - 0.0068).max(0), 0.006), doneAction: 2);
    var clean = LPF.ar(HPF.ar(raw, 37), 14000);
    var driven = (clean * 1.32).tanh / 1.32;
    OffsetOut.ar(out, Balance2.ar(driven[0], driven[1], pan, amp) * envelope);
});

prepareHits = { |rows|
    rows.collect { |hit|
        var beat, name, amp, rate, dur, pan, offset, window, start;
        # beat, name, amp, rate, dur, pan, offset = hit;
        window = windows[name];
        rate = rate ? naturalRate;
        dur = dur ? window[1];
        pan = pan ? window[2];
        // A reverse slice starts at the far end of its named source window.
        start = window[0] + (offset ? 0) + ((rate.neg.max(0)) * dur);
        [beat, (start * sourceRate).round.asInteger, dur, rate, amp, pan]
    }
};

(
    defs: [slice],
    load: { |trackRoot|
        var path = (
            trackRoot +/+ "../lattice-bloom/samples/breaks/break-164-fitted-160.wav"
        ).standardizePath;
        [2, path]
    },
    prepareHits: prepareHits,
    hits: { |variant| prepareHits.(bars.wrapAt(variant)) }
)
)
