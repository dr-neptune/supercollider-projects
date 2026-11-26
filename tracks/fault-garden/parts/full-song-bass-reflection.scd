// Bar 29. Catch the held B3 after its scoop and let its octave answer on the right.
(
    effect: { |body|
        var catch = \t_bassReflection.tr(0);
        var b = 59.midicps;
        // Favor the right channel because the quieter bowed B sits to the left.
        var fundamental = BPF.ar(body[1], b, 0.10);
        // Full-wave rectification doubles the cycles of the actual Terra note.
        var folded = fundamental.abs;
        var harmonic = BPF.ar(folded, b * 2, 0.19) + (BPF.ar(folded, b * 4, 0.15) * 0.65);
        var reflection = DelayN.ar(harmonic, 0.12, 0.12);
        var window = EnvGen.ar(Env.linen(0.032, 0.078, 0.093, 1, \sine), catch);
        Pan2.ar(reflection * window, 0.69, 2.25)
    },
    cues: [[115.32, \t_bassReflection, 1]]
)
