(
var breaks = (thisProcess.nowExecutingPath.dirname +/+ "breaks.scd").load;
var pickup, call, answer, ending, fills, bars;

// Two kick phrases take turns under the same backbeat. Hats outline eighths,
// with a little push or drag around the grid while the snares stay put.
pickup = [
    [0, \kickLow, 0.60, 0.97, 0.119], [0.50, \hatTight, 0.25],
    [1, \snareSoft, 0.47, 1, 0.108], [1.52, \hat, 0.31],
    [2, \kickHat, 0.64, 1.01, 0.114], [2.50, \hatEdge, 0.33, 1.04, 0.077],
    [3, \snare, 0.67, 1.03, 0.134], [3.52, \hatTight, 0.30],
    [3.82, \wire, 0.29, 1.23, 0.036, 0.15]
];

call = [
    [0, \kick, 0.83, 1, 0.132], [0.49, \hat, 0.44],
    [0.75, \kickDry, 0.44, 1.13, 0.060], [1, \snareHard, 0.86, 1.03, 0.145],
    [1.52, \hatEdge, 0.44, 1.09, 0.078], [1.76, \wire, 0.24, 1.16, 0.034, 0.18],
    [2, \kickLow, 0.79, 0.95, 0.129], [2.50, \hatOpen, 0.46, 1.06, 0.096],
    [2.75, \kickDry, 0.50, 1.07, 0.064], [3, \snare, 0.85, 1.03, 0.143],
    [3.51, \hatTight, 0.39]
];

answer = [
    [0, \kick, 0.83, 1, 0.132], [0.51, \hatEdge, 0.38, 1.04, 0.076],
    [1, \snareHard, 0.86, 1.03, 0.145], [1.51, \hat, 0.44],
    [1.75, \kickLow, 0.63, 0.97, 0.086], [2, \hatTight, 0.34],
    [2.50, \kickHat, 0.76, 1.01, 0.125], [2.51, \hat, 0.26, 1.08, 0.055],
    [3, \snare, 0.85, 1.03, 0.143]
];

ending = [
    [0, \kick, 0.83, 1, 0.132], [0.51, \hatEdge, 0.37, 1.02, 0.077],
    [1, \snareHard, 0.86, 1.03, 0.145], [1.51, \hat, 0.43],
    [1.75, \kickLow, 0.64, 0.97, 0.086], [2.50, \kickHat, 0.76, 1.01, 0.125],
    [3, \snare, 0.82, 0.95, 0.142]
];

// Answer the melody at the end of the even bars. Keep the fastest runs
// behind the fourth-beat snare, with short slices that leave the beat audible.
fills = [
    [],
    [[3.50, \hatTight, 0.37], [3.76, \wire, 0.32, 1.25, 0.039, -0.17]],
    [],
    [[3.48, \room, 0.30, -0.90, 0.056, -0.20],
        [3.64, \snareSoft, 0.47, 0.87, 0.031, -0.10],
        [3.74, \snareSoft, 0.43, 1.07, 0.030, 0.13],
        [3.84, \snareSoft, 0.42, 1.33, 0.029, -0.21],
        [3.94, \snareSoft, 0.39, 1.54, 0.027, 0.24]],
    [],
    [[3.49, \hatOpen, 0.32, 1.28, 0.084],
        [3.74, \wire, 0.30, -1.02, 0.031, 0.16],
        [3.87, \wire, 0.33, 1.28, 0.032, -0.20]],
    [],
    [[3.46, \snareSoft, 0.46, 1.33, 0.044, 0.17],
        [3.62, \snareSoft, 0.42, 1.07, 0.041, -0.13],
        [3.78, \snareSoft, 0.39, 0.83, 0.047, 0.08]]
];

bars = [pickup, answer, call, answer, call, answer, call, ending].collect { |groove, index|
    breaks[\prepareHits].(groove ++ fills[index]);
};
breaks[\hits] = { |bar| bars.wrapAt(bar) };
breaks;
)
