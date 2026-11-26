// The Held Chorus melody keeps its pitch classes while its accent lengths and
// registers open up. Upper replies can sound before a held lead note releases.
(
var phrases, articulations;

// Rows are [beat within bar, MIDI note, gate in beats, articulation, pan, amp].
phrases = [
    [
        [0.50, 68, 0.14, \clip,  0.05, 0.24], [1.49, 71, 1.32, \hold,  0.06, 0.24],
        [2.24, 68, 0.16, \clip, -0.16, 0.20], [2.76, 66, 0.17, \clip,  0.14, 0.21],
        [3.50, 64, 0.35, \step,  0.05, 0.20]
    ],
    [
        [0.50, 66, 0.16, \clip,  0.03, 0.23], [1.48, 71, 1.29, \hold,  0.07, 0.23],
        [2.22, 73, 0.14, \clip, -0.17, 0.21], [2.75, 59, 0.17, \clip,  0.14, 0.20]
    ],
    [
        [0.50, 68, 0.15, \clip,  0.03, 0.23], [1.50, 71, 0.42, \step,  0.08, 0.22],
        [2.24, 76, 1.34, \hold,  0.07, 0.22], [2.74, 73, 0.16, \clip, -0.19, 0.19]
    ],
    [
        [0.36, 71, 0.40, \step,  0.06, 0.21], [1.44, 73, 1.24, \hold,  0.07, 0.22],
        [2.23, 69, 0.15, \clip, -0.16, 0.20], [3.02, 64, 0.23, \step,  0.09, 0.20]
    ],

    // Keep B overhead while the busy replies move and let E leap E3 to E6.
    [
        [0.50, 56, 0.14, \clip, -0.10, 0.23], [1.49, 83, 1.39, \hold,  0.09, 0.19],
        [2.24, 80, 0.15, \clip, -0.19, 0.18], [2.76, 78, 0.16, \clip,  0.18, 0.17],
        [3.25, 52, 0.14, \clip, -0.13, 0.21], [3.50, 88, 0.15, \clip,  0.23, 0.16]
    ],
    [
        [0.50, 54, 0.17, \clip, -0.12, 0.22], [1.48, 71, 1.29, \hold,  0.03, 0.23],
        [2.22, 85, 0.15, \clip,  0.21, 0.17], [2.75, 83, 0.15, \clip, -0.22, 0.17]
    ],
    [
        [0.50, 56, 0.14, \clip, -0.09, 0.22], [1.50, 83, 0.38, \step,  0.12, 0.18],
        [2.24, 88, 1.34, \hold,  0.10, 0.17], [2.74, 73, 0.15, \clip, -0.22, 0.20],
        [3.12, 68, 0.12, \clip,  0.19, 0.17]
    ],
    [
        [0.36, 71, 0.37, \step,  0.05, 0.21], [1.44, 85, 0.16, \clip,  0.21, 0.18],
        [2.23, 69, 1.33, \hold,  0.04, 0.22], [2.91, 76, 0.13, \clip, -0.20, 0.17],
        [3.12, 52, 0.15, \clip,  0.18, 0.19]
    ],

    // A familiar return gathers the leaps into a longer final A.
    [
        [0.50, 68, 0.14, \clip,  0.05, 0.24], [1.49, 71, 1.32, \hold,  0.06, 0.24],
        [2.24, 80, 0.15, \clip, -0.19, 0.18], [2.76, 66, 0.17, \clip,  0.15, 0.21],
        [3.50, 64, 0.35, \step,  0.05, 0.20]
    ],
    [
        [0.50, 66, 0.32, \step,  0.04, 0.22], [1.48, 71, 1.27, \hold,  0.06, 0.23],
        [2.22, 73, 0.15, \clip, -0.17, 0.20], [2.75, 83, 0.16, \clip,  0.17, 0.17]
    ],
    [
        [0.50, 56, 0.13, \clip, -0.18, 0.22], [0.75, 80, 0.15, \clip,  0.21, 0.18],
        [1.50, 71, 0.44, \step,  0.06, 0.22], [2.24, 76, 1.32, \hold,  0.07, 0.22],
        [2.74, 73, 0.15, \clip, -0.19, 0.19]
    ],
    [
        [0.36, 71, 0.15, \clip, -0.12, 0.21], [1.20, 73, 0.16, \clip,  0.18, 0.21],
        [2.00, 69, 1.76, \hold,  0.03, 0.22], [2.54, 76, 0.15, \clip, -0.17, 0.17]
    ]
];

// Attack, release, and glide are seconds. Pressure and color rise into the
// held note, while the shorter articulations keep the familiar reed attack.
articulations = (
    clip: [0.019, 0.079, 0.018, [[0, 0, 0.76, 0.48, 0.10]]],
    step: [0.032, 0.148, 0.026, [[0, 0, 0.68, 0.43, 0.11], [0.62, 0, 0.54, 0.36, 0.10]]],
    hold: [0.038, 0.327, 0.036, [[0, 0, 0.62, 0.39, 0.10], [0.34, 0, 0.73, 0.49, 0.16],
        [0.79, 0, 0.55, 0.40, 0.11]]]
);

phrases.collect { |phrase, bar|
    phrase.collect { |note|
        var beat, pitch, gate, style, pan, amp, setting, positions;
        # beat, pitch, gate, style, pan, amp = note;
        setting = articulations[style];
        positions = setting[3].collect { |point| [point[0] * gate] ++ point.drop(1) };
        [(bar * 4) + beat, gate, pitch, 0, pan, amp, setting[0], positions, setting[1], setting[2]]
    }
}.flatten
)
