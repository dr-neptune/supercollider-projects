// The downbeats keep the E, D#, C#, A bass movement. The B-to-E and
// G#-to-C# replies echo each other at the same points in the lead phrase.
(
var phrases, articulations;

// Each hit gives a beat within the bar, MIDI pitch, hold in beats, and accent.
phrases = [
    [[0, 40, 0.95, \anchor], [1.20, 47, 0.23, \reply], [2, 52, 0.34, \reply], [3.22, 42, 0.21, \walk]],
    [[0, 39, 1.55, \anchor], [2, 47, 0.28, \reply], [3.17, 42, 0.24, \reply], [3.70, 39, 0.16, \walk]],
    [[0, 37, 1.00, \anchor], [1.20, 44, 0.24, \reply], [2, 49, 0.37, \reply], [3.27, 47, 0.23, \walk]],
    [[0, 33, 1.18, \anchor], [1.75, 40, 0.33, \reply], [2.61, 45, 0.42, \reply], [3.23, 47, 0.20, \walk]],

    // Leave the lead's end-of-bar E3–E6 jump open.
    [[0, 40, 0.79, \anchor], [1.20, 47, 0.24, \reply], [2, 40, 0.45, \reply]],
    [[0, 39, 1.50, \anchor], [1.75, 42, 0.26, \walk], [2.5, 47, 0.34, \reply], [3.20, 42, 0.27, \reply],
        [3.72, 39, 0.16, \walk]],
    [[0, 37, 1.00, \anchor], [1.20, 44, 0.26, \reply], [2, 49, 0.39, \reply], [3.53, 40, 0.22, \walk]],
    [[0, 33, 1.39, \anchor], [1.75, 40, 0.42, \reply], [2.56, 49, 0.24, \reply]],

    [[0, 40, 0.91, \anchor], [1.20, 47, 0.24, \reply], [2, 52, 0.39, \reply], [3.05, 44, 0.18, \walk],
        [3.32, 42, 0.15, \walk]],
    [[0, 39, 1.27, \anchor], [1.75, 47, 0.27, \reply], [2.5, 42, 0.35, \reply], [3.20, 49, 0.20, \walk],
        [3.65, 39, 0.18, \walk]],
    [[0, 37, 0.95, \anchor], [1.20, 44, 0.22, \reply], [2, 49, 0.40, \reply], [3.24, 47, 0.20, \walk],
        [3.61, 44, 0.19, \walk]],
    [[0, 33, 1.07, \anchor], [1.47, 40, 0.28, \reply], [1.90, 45, 0.26, \reply], [2.69, 40, 0.27, \walk],
        [3.23, 33, 0.66, \settle]]
];

// Amplitude, attack, release, and pressure/color waypoints. On the short
// answers the same Terra voice opens earlier, so pitches read through the kick.
articulations = (
    anchor: [0.263, 0.041, 0.23, [[0, 0, 0.65, 0.18, 0.09], [0.72, 0, 0.55, 0.12, 0.09]]],
    reply: [0.226, 0.023, 0.145, [[0, 0, 0.72, 0.25, 0.11], [0.64, 0, 0.53, 0.18, 0.09]]],
    walk: [0.180, 0.019, 0.12, [[0, 0, 0.62, 0.24, 0.10]]],
    settle: [0.228, 0.047, 0.37, [[0, 0, 0.58, 0.16, 0.09], [0.69, 0, 0.49, 0.10, 0.07]]]
);

phrases.collect { |phrase, bar|
    phrase.collect { |hit|
        var beat, pitch, hold, accent, articulation, points;
        # beat, pitch, hold, accent = hit;
        articulation = articulations[accent];
        points = articulation[3].collect { |point| [point[0] * hold] ++ point.drop(1) };
        [(bar * 4) + beat, hold, pitch, 0, 0, articulation[0], articulation[1], points, articulation[2], 0.05]
    }
}.flatten
)
