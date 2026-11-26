// Bars 21–36 of the song. Beats in this part are relative to the first low E.
(
var phrases, articulations, bass, drone, replies;

// Onset within the bar, pitch, hold in beats, attack type and optional scoop.
// Each four-bar phrase starts low. The B-to-E answer grows a little taller
// with each return, then comes back to its opening octave for the handoff.
phrases = [
    [[0, 40, 0.91, \anchor], [1.21, 47, 0.15, \pickup], [2.00, 52, 0.48, \accent, -62],
        [2.95, 44, 0.22, \pluck], [3.47, 42, 0.15, \pickup]],
    [[0, 39, 0.74, \anchor], [1.49, 47, 0.31, \pluck], [2.18, 51, 0.19, \pickup],
        [2.51, 54, 0.43, \ring], [3.30, 47, 0.18, \pluck]],
    [[0, 37, 0.88, \anchor], [1.21, 44, 0.16, \pickup], [1.77, 49, 0.40, \accent, -53],
        [2.63, 52, 0.27, \pluck], [3.48, 47, 0.15, \pickup]],
    [[0, 33, 0.90, \anchor], [1.60, 40, 0.25, \pluck], [2.07, 45, 0.61, \ring]],

    [[0, 40, 0.75, \anchor], [1.04, 47, 0.14, \pickup], [1.56, 52, 0.28, \accent],
        [2.15, 56, 0.41, \ring, -54], [3.01, 54, 0.17, \pluck], [3.46, 52, 0.20, \pluck]],
    [[0, 39, 0.76, \anchor], [1.26, 51, 0.15, \pickup], [1.65, 54, 0.26, \pluck],
        [2.23, 59, 0.68, \ring, -72], [3.46, 54, 0.16, \pickup]],
    [[0, 37, 1.05, \anchor], [1.45, 44, 0.19, \pickup], [2.05, 49, 0.26, \accent],
        [2.65, 56, 0.34, \pluck], [3.31, 52, 0.22, \pluck]],
    [[0, 33, 0.85, \anchor], [1.49, 52, 0.27, \pluck], [2.18, 49, 0.18, \pickup],
        [2.53, 45, 0.60, \ring]],

    // Highest reply. The short run leads to one held arrival and an open beat.
    [[0, 40, 0.71, \anchor], [1.12, 47, 0.16, \pickup], [1.63, 52, 0.16, \pluck],
        [2.02, 54, 0.12, \pickup], [2.29, 56, 0.12, \pluck], [2.60, 59, 0.80, \ring, -64]],
    [[0, 39, 0.58, \anchor], [0.91, 47, 0.15, \pickup], [1.44, 54, 0.36, \accent],
        [2.20, 51, 0.24, \pluck], [3.18, 42, 0.22, \pluck]],
    [[0, 37, 0.82, \anchor], [1.11, 44, 0.15, \pickup], [1.61, 49, 0.15, \pluck],
        [2.00, 52, 0.42, \accent, -58], [2.71, 56, 0.22, \pluck], [3.40, 47, 0.16, \pickup]],
    [[0, 33, 1.18, \anchor], [1.58, 40, 0.18, \pickup], [2.15, 45, 0.73, \ring]],

    [[0, 40, 0.91, \anchor], [1.21, 47, 0.15, \pickup], [2.00, 52, 0.48, \accent, -62],
        [2.95, 56, 0.24, \pluck], [3.49, 54, 0.16, \pickup]],
    [[0, 39, 0.80, \anchor], [1.28, 47, 0.23, \pluck], [1.83, 51, 0.17, \pickup],
        [2.29, 54, 0.58, \ring], [3.47, 47, 0.17, \pickup]],
    [[0, 37, 0.81, \anchor], [1.18, 44, 0.15, \pickup], [1.71, 49, 0.23, \accent],
        [2.26, 47, 0.21, \pluck], [2.79, 44, 0.19, \pluck], [3.31, 40, 0.23, \pluck]],
    [[0, 33, 1.12, \anchor], [1.59, 40, 0.18, \pickup], [2.12, 45, 0.46, \ring, -47]]
];

// Gain, attack and release in seconds, then pressure/color over the gate.
articulations = (
    anchor: [0.278, 0.012, 0.084, [[0, 0.80, 0.27], [0.26, 0.65, 0.18], [0.78, 0.52, 0.14]]],
    pickup: [0.172, 0.008, 0.038, [[0, 0.70, 0.29], [0.44, 0.48, 0.15]]],
    pluck: [0.228, 0.010, 0.052, [[0, 0.81, 0.34], [0.25, 0.67, 0.24], [0.76, 0.54, 0.16]]],
    accent: [0.262, 0.010, 0.072, [[0, 0.87, 0.40], [0.23, 0.73, 0.27], [0.74, 0.57, 0.18]]],
    ring: [0.238, 0.016, 0.104, [[0, 0.77, 0.33], [0.26, 0.68, 0.28], [0.80, 0.53, 0.17]]]
);

bass = phrases.collect { |bar, index|
    bar.collect { |note|
        var beat, pitch, hold, role, scoop, shape, points;
        # beat, pitch, hold, role, scoop = note;
        shape = articulations[role];
        points = shape[3].collect { |point, i|
            [point[0] * hold, if(i == 0) { scoop ? 0 } { 0 }, point[1], point[2], 0.085]
        };
        [(index * 4) + beat, hold, pitch, 0, 0, shape[0], shape[1], points, shape[2], 0.012]
    }
}.flatten;

// A low-pressure common tone and short pairs of chord notes answer in the gaps.
drone = [0.38, 15.75, 31.92, 47.78].collect { |beat, index|
    [beat, [14.2, 14.5, 14.0, 14.32][index], 59, 0, -0.29, 0.091, 0.38,
        [[0, 0, 0.29, 0.13, 0.08], [5.2, 0, 0.47, 0.22, 0.13], [10.8, 0, 0.35, 0.16, 0.09]],
        0.89, 0.13]
};

replies = [
    [2.66, 68, 0.61, 0.37, 0.087], [2.79, 64, 0.52, -0.41, 0.074],
    [7.63, 66, 0.56, 0.39, 0.093], [11.55, 64, 0.64, 0.38, 0.083],
    [14.99, 61, 0.63, -0.37, 0.078], [15.16, 64, 0.61, 0.41, 0.091],
    [19.76, 66, 0.65, 0.36, 0.087], [23.26, 63, 0.47, -0.35, 0.077],
    [27.75, 64, 0.58, 0.41, 0.082], [31.17, 69, 0.47, 0.39, 0.085],
    [31.30, 64, 0.54, -0.40, 0.078], [35.63, 66, 0.54, -0.38, 0.085],
    [39.29, 66, 0.52, 0.42, 0.089], [39.54, 63, 0.42, -0.42, 0.078],
    [43.72, 64, 0.62, 0.39, 0.088], [47.26, 61, 0.46, 0.41, 0.082],
    [47.40, 64, 0.50, -0.40, 0.075], [51.87, 66, 0.44, 0.39, 0.087],
    [55.16, 63, 0.57, -0.38, 0.076], [59.65, 64, 0.61, 0.36, 0.092],
    [62.73, 64, 0.44, -0.38, 0.077], [62.91, 61, 0.40, 0.38, 0.083]
].collect { |note|
    var beat, pitch, hold, pan, amp;
    # beat, pitch, hold, pan, amp = note;
    [beat, hold, pitch, 0, pan, amp, 0.075,
        [[0, 0, 0.39, 0.14, 0.11], [hold * 0.56, 0, 0.48, 0.25, 0.15]], 0.24, 0.12]
};

(bass ++ drone ++ replies).sort { |a, b| a[0] < b[0] }
)
