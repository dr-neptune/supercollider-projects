// Printed snare reflections. Rows give the bar, beat from its downbeat, tape
// position in seconds, length in seconds, playback rate, level and pan.
(
[
    // Let the first backbeat open up; cut the room before the next low kick.
    [65, 1.00, 0.000, 0.273,  1.00, 0.44,  0.00],
    [67, 3.02, 0.033, 0.240,  0.94, 0.41, -0.11],
    [68, 3.00, 0.000, 0.144,  1.00, 0.48,  0.04],
    [68, 3.50, 0.238, 0.080, -0.96, 0.56, -0.26],
    [68, 3.79, 0.105, 0.049,  1.27, 0.46,  0.21],

    // A single answer between phrases, then three gates on the rolling fill.
    [70, 3.08, 0.039, 0.245,  1.06, 0.41,  0.14],
    [72, 3.00, 0.000, 0.129,  0.95, 0.51, -0.03],
    [72, 3.43, 0.277, 0.100, -1.14, 0.61,  0.23],
    [72, 3.78, 0.122, 0.050,  1.40, 0.52, -0.26],
    [74, 1.00, 0.015, 0.212,  0.91, 0.39, -0.07],

    // Broaden the first throw, then shorten the fragments on each return.
    [76, 3.01, 0.000, 0.170,  1.02, 0.52,  0.00],
    [76, 3.60, 0.212, 0.081, -1.02, 0.58, -0.24],
    [76, 3.88, 0.087, 0.032,  1.44, 0.50,  0.21],
    [78, 3.03, 0.029, 0.159,  0.94, 0.47,  0.10],
    [78, 3.56, 0.240, 0.095, -1.04, 0.62,  0.26],
    [78, 3.87, 0.098, 0.034,  1.34, 0.49, -0.21],
    [79, 3.00, 0.000, 0.110,  1.06, 0.49,  0.00],
    [79, 3.38, 0.284, 0.082, -1.30, 0.62, -0.22],
    [79, 3.68, 0.174, 0.050,  1.12, 0.51,  0.20],
    [79, 3.87, 0.108, 0.029,  1.46, 0.46, -0.14],

    // The final backbeat throws one short shadow. Two slices fold it shut
    // more than a tenth of a second before the minor turn on beat three.
    [80, 1.00, 0.012, 0.102,  1.02, 0.45,  0.00],
    [80, 1.34, 0.226, 0.061, -1.17, 0.55,  0.17],
    [80, 1.55, 0.141, 0.042,  0.87, 0.49, -0.13]
].collect { |row|
    var bar, beat, head, dur, rate, amp, pan;
    # bar, beat, head, dur, rate, amp, pan = row;
    [((bar - 1) * 4) + beat, (head * 48000).round.asInteger, dur, rate, amp, pan]
}
)
