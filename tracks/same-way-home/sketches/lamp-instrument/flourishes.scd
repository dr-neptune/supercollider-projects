// Brief ornaments at phrase endings in the Lamp Reply drum score.
(
var quintuplet, septuplet, threefold, placements;

quintuplet = { |append, beat, gain|
    5.do { |slot|
        append.(beat + (slot / 5), [\hat, \ghost, \snare, \hat, \ghost][slot],
            [0.115, 0.17, 0.09, 0.13, 0.15][slot] * gain,
            [-0.16, 0.12].wrapAt(slot));
    };
};
septuplet = { |append, beat, gain|
    7.do { |slot|
        append.(beat + (slot / 7), [\hat, \ghost, \snare, \hat, \ghost, \hat, \snare][slot],
            [0.125, 0.16, 0.08, 0.115, 0.16, 0.13, 0.085][slot] * gain,
            [0.16, -0.12].wrapAt(slot));
    };
};
threefold = { |append, beat, gain|
    // Three three-stroke phrases, with one fifth-beat rest between them.
    3.do { |repeat|
        3.do { |stroke|
            append.(beat + (((repeat * 4) + stroke) / 5),
                [\hat, \ghost, \snare][stroke],
                [0.105, 0.17, 0.095][stroke] * (1 + (repeat * 0.07)) * gain,
                [-0.1, 0.1, 0].wrapAt(stroke));
        };
    };
};

// Start beat, landing beat, pattern, gain.
placements = [
    [119, 120, quintuplet, 0.56],   // Walking together, before the next chord
    [167, 168, quintuplet, 0.68],   // The familiar reply moves to B-flat
    [223, 224, septuplet, 0.74],    // The last full groove before the pause
    [327, 328, quintuplet, 1],      // The three approved return fills
    [335, 336, septuplet, 1],
    [349.8, 352, threefold, 1],
    [415, 416, quintuplet, 0.82],   // The four-bar drum turn
    [519, 520, septuplet, 1.07]     // The shared phrase after the vocal clears
];
~swhFlourishWindows = placements.collect { |placement| placement.keep(2) };

~swhAddFlourishes = { |original|
    var flourishes = List.new, retained, append;
    append = { |beat, kind, amp, pan|
        flourishes.add((kind: kind, beat: beat, duration: 0.15,
            amp: amp, pan: pan, rate: 1, wet: 0.08));
    };
    placements.do { |placement|
        placement[2].(append, placement[0], placement[3]);
    };
    retained = original.reject { |event|
        var kind = event[\kind], beat = event[\beat];
        var isOrnament = [\hat, \ghost].includes(kind) or: {
            kind == \snare and: {event[\amp] < 0.17}
        };
        isOrnament and: {~swhFlourishWindows.any { |window|
            beat >= window[0] and: {beat < window[1]}
        }}
    };
    (retained ++ flourishes.asArray).sortBy(\beat);
};
)
