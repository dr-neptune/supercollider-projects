// Same Way Home: long major-colour spans and unhurried, ornate phrase answers.
// Absolute quarter-note beats; durations are musical holds, releases are seconds.
(
var events = List.new, chords, add, vocalOverlap, phrase, pianoPhrase;
var total = 704, bassGaps = [[168, 184], [464, 496]];
var voicings = (
    f9: [53, 60, 64, 67, 69], f69: [53, 57, 60, 62, 67],
    bbLydian: [58, 62, 65, 69, 72, 76],
    c69: [55, 60, 62, 64, 69], cSus: [55, 60, 62, 65, 69],
    gm9: [55, 58, 62, 65, 69], dm9: [57, 60, 64, 65, 69]
);
add = { |kind, beat, duration, pitch, amp, pan = 0, wet = 0.7, attack = 0.025, release = 2|
    if((beat >= 0) and: { beat < total }) {
        events.add((kind: kind, beat: beat, duration: duration.min(total - beat),
            pitch: pitch, amp: amp, pan: pan, wet: wet, attack: attack, release: release));
    };
};
vocalOverlap = { |beat, duration|
    (~swxVocalWindows ? []).any { |window|
        (beat < (window[1] + 1.25)) and: { (beat + duration) > (window[0] - 0.75) }
    }
};
// Each row is [first bar, last bar, voicing, bass MIDI, energy].
// Dm and Gm are fleeting colours, with F occupying the opening, returns and ending.
chords = [
    [0, 6, \f9, 41, 0.72], [6, 10, \bbLydian, 34, 0.70],
    [10, 12, \cSus, 36, 0.72], [12, 16, \f69, 41, 0.78],
    [16, 22, \f9, 41, 0.88], [22, 26, \bbLydian, 34, 0.90],
    [26, 28, \c69, 36, 0.90], [28, 34, \f69, 41, 0.93],
    [34, 38, \bbLydian, 34, 0.87], [38, 40, \cSus, 36, 0.78],
    [40, 42, \f9, 41, 0.70], [42, 46, \bbLydian, nil, 0.60],
    [46, 48, \c69, 36, 0.72],
    [48, 54, \f69, 41, 0.98], [54, 58, \bbLydian, 34, 0.96],
    [58, 60, \gm9, 31, 0.85], [60, 64, \c69, 36, 0.96],
    [64, 68, \f9, 41, 1.00], [68, 70, \bbLydian, 34, 0.95],
    [70, 72, \f69, 36, 0.83],
    [72, 78, \f9, 41, 0.68], [78, 82, \bbLydian, 34, 0.66],
    [82, 84, \cSus, 36, 0.66], [84, 88, \f69, 41, 0.76],
    [88, 94, \f9, 41, 0.98], [94, 98, \bbLydian, 34, 0.97],
    [98, 100, \c69, 36, 0.95], [100, 102, \dm9, 38, 0.87],
    [102, 106, \f69, 33, 0.97], [106, 110, \bbLydian, 34, 0.95],
    [110, 112, \cSus, 36, 0.78],
    [112, 116, \f9, 41, 0.66], [116, 122, \bbLydian, nil, 0.56],
    [122, 124, \cSus, nil, 0.57], [124, 128, \f69, 41, 0.75],
    [128, 134, \f9, 41, 1.00], [134, 138, \bbLydian, 34, 1.00],
    [138, 140, \c69, 36, 0.98], [140, 146, \f69, 41, 1.00],
    [146, 150, \bbLydian, 34, 0.97], [150, 152, \cSus, 36, 0.88],
    [152, 158, \f9, 41, 0.97], [158, 160, \bbLydian, 34, 0.86],
    [160, 164, \f69, 41, 0.86],
    [164, 168, \f9, 41, 0.72], [168, 171, \bbLydian, 34, 0.64],
    [171, 172, \cSus, 36, 0.61], [172, 176, \f69, 41, 0.58]
];
~swxChordSpans = chords.collect { |row|
    (beat: row[0] * 4, duration: (row[1] - row[0]) * 4,
        name: row[2], pitches: voicings[row[2]], bass: row[3])
};
chords.do { |row, chordIndex|
    var start = row[0] * 4, span = (row[1] - row[0]) * 4;
    var notes = voicings[row[2]], energy = row[4], hold, bassHold;
    // Six-bar phrases stay continuous; shorter spans overlap softly into the next.
    hold = (span + 0.6).max(8).min(24).min(total - start);
    notes.do { |pitch, index|
        var spread = (index / (notes.size - 1)) - 0.5;
        var level = (0.023 + (energy * 0.008)) * if(notes.size > 5) { 0.92 } { 1 };
        add.(\pad, start, hold, pitch, level, spread * 0.96, 0.78,
            1.15 + ((chordIndex % 3) * 0.2), 2.7 + ((chordIndex % 2) * 0.5));
    };
    if(row[3].notNil) {
        bassHold = (span + 0.65).min(total - start);
        bassGaps.do { |gap|
            if((start < gap[0]) and: { (start + bassHold) > gap[0] }) {
                bassHold = gap[0] - start;
            };
        };
        add.(\bass, start, bassHold, row[3], 0.09 + (energy * 0.036),
            0, 0.25, 0.018, 1.1);
    };
};
// A4-E5-D5 remains recognisable. Answers continue toward the major third or tonic.
// Phrase rows are [offset, pitch, hold]; overlapping notes bloom into the cloud bus.
phrase = { |start, rows, strength = 1, pan = 0|
    rows.do { |row, index|
        var beat = start + row[0], hold = row[2];
        var grace = hold < 0.7, overlap = vocalOverlap.(beat, hold);
        var level = if(grace) { 0.047 } { 0.071 } * strength;
        // Preserve only a very quiet, long anchor if it overlaps a sung window.
        if(overlap.not or: { hold >= 3.5 }) {
            if(overlap) { level = level * 0.39 };
            add.(\lead, beat, hold, row[1], level, pan + ((index % 3 - 1) * 0.045),
                0.88, 0.015, if(grace) { 1.6 } { 2.35 });
        };
    };
};
phrase.(1, [[0,69,3.8],[4,76,3.0],[7.2,74,3.0],[10.5,72,3.6],[14.3,69,3.8]], 0.90, -0.10);
phrase.(66, [[0,69,3],[3,76,2.5],[5.5,74,2.7],[8.5,72,3.5],[12.5,69,2.0],
    [14.5,67,0.55],[15,69,0.5],[15.5,72,3.4]], 0.93, 0.08);
phrase.(94, [[0,74,2.2],[2.4,72,2.0],[4.4,69,2.7],[7.4,67,1.5],[9,69,3.8]], 0.89, -0.12);
phrase.(136, [[0,69,2.8],[3.1,76,2.6],[6,74,2.4],[8.7,72,2.4],[11.4,69,3.0],
    [14.7,72,0.5],[15.2,74,0.5],[15.7,77,4.0]], 0.96, 0.10);
// The first transition lets the repeated echo decay with only a soft upper answer.
phrase.(178, [[0,76,3.6],[4,72,4.2]], 0.68, -0.14);
phrase.(193, [[0,69,3],[3.3,72,2.4],[6,77,3.8]], 0.94, -0.10);
phrase.(229, [[0,76,2.2],[2.5,74,2.6],[5.5,72,3.0],[9,69,2.4],[12,67,0.5],
    [12.5,69,0.5],[13,72,3.4]], 1.00, 0.12);
phrase.(253, [[0,74,2.6],[3,72,2.5],[5.8,69,3.4],[10,77,4.2]], 0.96, -0.09);
phrase.(279, [[0,76,2.4],[2.6,74,2.0],[5,72,3.5]], 0.87, 0.08);
// Suspended high-window section: fewer notes, longer holds, no recurrent runs.
phrase.(292, [[0,69,4.3],[5,76,4.0]], 0.76, -0.12);
phrase.(327, [[0,74,4.3],[5,72,4.0],[10,69,4.8]], 0.78, 0.12);
phrase.(355, [[0,69,3.0],[3.1,76,2.6],[6,74,2.8],[9,72,3.4],
    [13,74,0.5],[13.5,76,0.5],[14,77,4.0]], 1.04, -0.08);
phrase.(377, [[0,76,2.8],[3,74,2.6],[6,72,3.5]], 0.98, 0.08);
phrase.(420, [[0,77,3.8],[4.2,76,2.5],[7,74,2.6],[10,72,3.4],[14,69,4.0]], 1.05, 0.10);
phrase.(441, [[0,74,3.6],[4.2,72,3.8],[8.5,69,4.6]], 0.92, -0.10);
// Still air deliberately contains no moving lead beneath the exposed vocal.
phrase.(505, [[0,69,3.3],[3.7,72,3.1],[7.3,77,4.6]], 0.81, 0.10);
phrase.(521, [[0,69,2.8],[3,76,2.6],[6,74,2.4],[8.7,72,2.8],[12,69,2.8],
    [15,67,0.5],[15.5,69,0.5],[16,72,0.5],[16.5,77,4.5]], 1.12, -0.10);
phrase.(547, [[0,76,2.6],[3,74,2.4],[5.7,72,3.4],[9.4,69,3.8]], 1.02, 0.10);
phrase.(593, [[0,74,2.4],[2.7,72,2.2],[5.2,69,2.5],[8,72,0.5],
    [8.5,74,0.5],[9,77,4.2]], 1.10, -0.08);
// The complete last sung phrase receives a clear major cadence after it ends.
phrase.(656, [[0,76,2.6],[3,74,2.5],[6,72,3.2],[9.5,69,3.8]], 0.91, 0.10);
phrase.(685, [[0,72,3.5],[4.4,69,3.6],[9,77,4.2]], 0.70, -0.06);
// Sparse D5-sample counterline: upper chord tones and open, slowly fading dyads.
pianoPhrase = { |start, rows, strength = 1|
    rows.do { |row, index|
        var beat = start + row[0], hold = row[2];
        if(vocalOverlap.(beat, hold).not) {
            add.(\piano, beat, hold, row[1], 0.054 * strength,
                if(index.even) { -0.24 } { 0.24 }, 0.65, 0.01, 2.2);
        };
    };
};
pianoPhrase.(65, [[0,77,2.6],[9,76,2.5],[19,72,3.0]], 0.83);
pianoPhrase.(137, [[0,72,3.2],[10,77,3.0],[17,74,3.5]], 0.91);
pianoPhrase.(193, [[0,77,3.4],[7,81,2.8]], 0.93);
pianoPhrase.(228, [[0,74,2.9],[8,69,3.6],[18,72,3.5]], 1.03);
pianoPhrase.(260, [[0,77,3.2],[10,76,3.7],[22,72,3.6]], 0.94);
pianoPhrase.(330, [[0,77,3.5],[12,72,4.0]], 0.76);
pianoPhrase.(356, [[0,77,3.2],[12,81,3.2],[24,76,3.6]], 1.00);
pianoPhrase.(420, [[0,74,3.0],[11,72,3.2],[23,77,4.0]], 1.00);
pianoPhrase.(505, [[0,77,4.0]], 0.81);
pianoPhrase.(522, [[0,77,3.2],[9,81,3.0],[20,76,3.4],[31,72,3.5]], 1.14);
pianoPhrase.(593, [[0,77,3.5],[10,81,3.0]], 1.08);
pianoPhrase.(657, [[0,77,3.4],[8,72,3.7]], 0.88);
pianoPhrase.(686, [[0,77,4.0],[9,69,4.0]], 0.68);
~swxTonalEvents = events.asArray.sort { |a, b| a[\beat] < b[\beat] };
)
