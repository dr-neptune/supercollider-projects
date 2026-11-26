// Accepted bar 48 snare return.
(
var strings = { |drums|
    var hit = \t_strings.tr(0);
    var window = EnvGen.ar(Env([0, 1, 1, 0], [0.002, 0.135, 0.008]), hit);
    var wire = HPF.ar(Mix(drums) * 0.5, 145) * window;
    // Each course has a near-unison partner. E and B ring longer than the high A.
    var notes = [57, 64, 71, 76, 81, 83];
    var levels = [0.70, 0.87, 1.0, 0.62, 0.36, 0.23];
    var decay = [5.2, 6.5, 7.1, 5.0, 3.7, 3.3];
    var pans = [-0.18, -0.53, 0.48, 0.63, 0.12, -0.65];
    var cents = [3, -4, 5, -3, 4, -5];
    var sounding = Mix.fill(notes.size, { |i|
        var f = notes[i].midicps;
        var left = Ringz.ar(wire, f, decay[i]);
        var right = Ringz.ar(wire, f * (cents[i] / 100).midiratio, decay[i] * 0.87);
        var course = DelayC.ar(left + (right * 0.62), 0.09, i * 0.013);
        Pan2.ar(course, pans[i], levels[i])
    });
    var bloom = EnvGen.ar(Env([0, 0.13, 0.87, 1, 0.77, 0],
        [0.07, 0.43, 0.50, 0.42, 1.75], [1, 1, -2, -1, -3]), hit);
    LPF.ar(sounding * 0.07, 3400).tanh * bloom * 0.22
};
(effect: strings, cues: [[(47 * 4) + 1, \t_strings, 1]])
)
