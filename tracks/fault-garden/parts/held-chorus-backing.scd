// Bass, common-tone drone and overlapping chord notes for Held Chorus.
(
{ |extend = false, bassLine|
    var bassPitches = [40, 39, 37, 33, 40, 39, 37, 33];
    var droneOnsets = [0.20, 15.76];
    var bass, sharedDrone, chords;

    if(extend) {
        bassPitches = bassPitches ++ [40, 39, 37, 33];
        droneOnsets = droneOnsets.add(31.76);
    };

    // The bass spells out E, B/D#, C#m, A under the largely stationary upper notes.
    bass = bassPitches.collect { |note, bar|
        var hold = if(bar == (bassPitches.size - 1), 3.82, 3.42);
        var amp = [0.23, 0.22, 0.23, 0.20].wrapAt(bar);
        [bar * 4, hold, note, 0, 0, amp, 0.15,
            [[0, 0, 0.51, 0.08, 0.08], [1.35, 0, 0.65, 0.14, 0.13],
                [2.80, 0, 0.52, 0.10, 0.10]], 0.74, 0.10]
    };

    // Common B stays through the changes as fifth, root, seventh and ninth.
    sharedDrone = droneOnsets.collect { |onset|
        [onset, 15.24, 59, 0, -0.31, 0.13, 0.43,
            [[0, 0, 0.36, 0.10, 0.10], [3.3, 0, 0.56, 0.23, 0.16],
                [7.6, 0, 0.43, 0.19, 0.11], [11.8, 0, 0.52, 0.29, 0.17]], 1.45, 0.15]
    };

    // [beat, hold, MIDI pitch, pan, amplitude, attack, release]. Sustained chord
    // tones arrive and let go at staggered times, with the B drone holding the join.
    chords = [
        [0.00, 3.24, 56,  0.30, 0.165, 0.24, 1.28],
        [0.82, 4.98, 66, -0.42, 0.082, 0.46, 1.04],
        [3.90, 3.44, 54,  0.27, 0.139, 0.31, 1.26],
        [5.05, 2.71, 61,  0.43, 0.106, 0.32, 1.19],
        [7.94, 6.46, 64,  0.27, 0.143, 0.29, 1.31],
        [8.75, 2.83, 56, -0.40, 0.113, 0.35, 1.18],
        [11.90, 3.38, 57, -0.40, 0.130, 0.32, 1.15],
        [12.37, 5.12, 61,  0.39, 0.110, 0.38, 1.19],
        [15.92, 3.32, 56,  0.30, 0.168, 0.25, 1.28],
        [16.82, 5.06, 66, -0.42, 0.089, 0.42, 1.14],
        [19.88, 3.52, 54,  0.27, 0.142, 0.30, 1.28],
        [21.02, 2.75, 61,  0.40, 0.114, 0.30, 1.22],
        [23.93, 7.80, 64,  0.27, 0.162, 0.27, 1.48],
        [24.62, 2.81, 56, -0.40, 0.119, 0.32, 1.17],
        [27.89, 3.95, 57, -0.40, 0.144, 0.30, 1.42],
        [28.39, 3.54, 61,  0.39, 0.124, 0.34, 1.33]
    ];
    if(extend) {
        chords = chords ++ [
            [31.92, 3.31, 56,  0.30, 0.155, 0.27, 1.26],
            [32.82, 4.91, 66, -0.42, 0.089, 0.42, 1.10],
            [35.90, 3.44, 54,  0.27, 0.142, 0.30, 1.24],
            [37.04, 2.68, 61,  0.40, 0.111, 0.30, 1.16],
            [39.94, 7.82, 64,  0.27, 0.155, 0.28, 1.48],
            [40.71, 2.76, 56, -0.40, 0.117, 0.35, 1.14],
            [43.91, 3.89, 57, -0.40, 0.136, 0.31, 1.34],
            [44.39, 3.53, 61,  0.39, 0.120, 0.34, 1.30]
        ];
    };
    chords = chords.collect { |tone|
        var onset, hold, pitch, pan, amp, attack, release;
        # onset, hold, pitch, pan, amp, attack, release = tone;
        [onset, hold, pitch, 0, pan, amp, attack,
            [[0, 0, 0.37, 0.16, 0.11], [hold * 0.45, 0, 0.51, 0.28, 0.19],
                [hold * 0.78, 0, 0.45, 0.23, 0.14]], release, 0.12]
    };

    (bassLine ? bass) ++ sharedDrone ++ chords
}
)
