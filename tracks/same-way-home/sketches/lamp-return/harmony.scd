// Harmony follows the encounter; the reply moves into the returning bass.
(
var events = List.new, add, chord, lead, lamp, overlapsVoice, rows;
var voicings = (
    f9: [53, 60, 64, 67, 69], f69: [53, 57, 60, 62, 67],
    bb: [58, 62, 65, 69, 76], c69: [55, 60, 62, 64, 69],
    sus: [55, 60, 62, 65, 69], fClose: [57, 60, 64, 67],
    bbClose: [57, 62, 65, 69], cClose: [55, 60, 62, 64],
    common: [57, 64, 69, 76]
);
add = { |kind, beat, pitch, duration, amp, pan = 0, wet = 0.85, release = 2.2|
    events.add((kind: kind, beat: beat, pitch: pitch, duration: duration.min(640 - beat),
        amp: amp, pan: pan, wet: wet, attack: if(kind == \pad, 1.2, 0.015), release: release));
};
overlapsVoice = { |beat, duration|
    ~swiVocalWindows.any { |w| beat < (w[1] + 1) and: {(beat + duration) > (w[0] - 1)} }
};
lead = { |start, notes, amp = 0.062, pan = -0.1|
    notes.do { |n|
        var at = start + n[0], gain = amp;
        if(overlapsVoice.(at, n[2])) { gain = gain * 0.32 };
        add.(\lead, at, n[1], n[2], gain, pan, 0.90, 2.0);
    };
};
lamp = { |start, amp = 0.060, transpose = 0|
    ~swiLampCell.do { |n| add.(\lead, start + n[0], n[1] + transpose, n[2], amp, 0.08, 0.86, 2.1) };
};
// Start/end are bars. Bass inversions loosen the repeated tonic route.
rows = [
    [0, 8, \f9, 41], [8, 12, \bb, 34], [12, 16, \f69, 33],
    [16, 24, \f69, 41], [24, 30, \bb, 34], [30, 36, \c69, 40],
    [36, 42, \f9, 41], [42, 48, \bb, 34], [48, 52, \sus, 36], [52, 56, \f69, 33],
    [56, 60, \fClose, 41], [60, 66, \fClose, nil], [66, 72, \bbClose, nil],
    [72, 76, \cClose, 40], [76, 80, \fClose, 41],
    [80, 88, \f69, nil], [88, 94, \bb, 34], [94, 100, \c69, 40],
    [100, 104, \f9, 41], [104, 110, \bb, 38], [110, 116, \f69, 33],
    [116, 120, \sus, 36], [120, 126, \f9, nil], [126, 130, \bb, 34],
    [130, 136, \f69, 41], [136, 142, \bb, 34], [142, 148, \f9, 41],
    [148, 154, \f69, 33], [154, 158, \common, 40], [158, 160, \common, nil]
];
~swiChordSpans = rows.collect { |r| (beat: r[0] * 4, duration: (r[1] - r[0]) * 4,
    name: r[2], pitches: voicings[r[2]], bass: r[3]) };
chord = { |r|
    var at = r[0] * 4, span = (r[1] - r[0]) * 4, notes = voicings[r[2]];
    var close = r[0] >= 56 and: {r[0] < 80};
    var hold = (span + 0.5).min(640 - at);
    notes.do { |pitch, i|
        add.(\pad, at, pitch, hold, if(close, 0.048, 0.029),
            (i / (notes.size - 1) - 0.5) * if(close, 0.28, 0.9),
            0.75, if(close, 1.9, 2.8));
    };
    if(r[3].notNil) {
        var bassHold = (span + 0.5).min(640 - at);
        if(r[1] == 60 or: {r[1] == 158}) { bassHold = span };
        add.(\bass, at, r[3], bassHold, if(close, 0.09, 0.122), 0, 0.2, 1.1);
    };
};
rows.do(chord);
// The three answering notes become a connected bass melody, followed by F.
[320, 336, 480].do { |at|
    [[0,33,1.8],[1.5,40,2.2],[3.5,38,4.5],[7.5,41,24.5]].do { |n|
        add.(\bass, at + n[0], n[1], n[2], 0.125, 0, 0.2, 1.1);
    };
};
// Teach the answer sparingly, leave it recognisable at the close encounter.
lamp.(8.5, 0.056);
lamp.(76.5, 0.059); lamp.(108.5, 0.060); lamp.(148.5, 0.063);
lamp.(180.5, 0.063); lamp.(212.5, 0.055);
lamp.(240.5, 0.070);
lamp.(278.5, 0.055); lamp.(304.5, 0.061);
// Post-encounter piano and synth share its spacing, then lengthen their answers.
[328.5, 360.5, 424.5, 456.5, 512.5, 544.5].do { |at, index|
    lamp.(at, 0.052 + ((index % 2) * 0.007));
};
lead.(122, [[0,72,3.5],[4,74,2.5],[7,76,3],[11,77,4]], 0.061, -0.12);
lead.(194, [[0,77,3],[3.5,76,2.5],[6.5,74,3.4],[10.5,72,4]], 0.064, -0.08);
lead.(378, [[0,74,3],[4,72,3],[8,69,4],[13,67,1.1],[14.5,69,3.2]], 0.058, -0.12);
lead.(402, [[0,72,2.8],[3.5,74,3],[7.5,77,4],[13,76,3.8]], 0.061, 0.12);
lead.(446, [[0,77,3.2],[4,76,2.8],[8,74,3.4],[12,72,4]], 0.059, -0.08);
lead.(528, [[0,69,3.6],[4.5,72,3],[8.5,77,5]], 0.065, -0.1);
lamp.(552.5, 0.058); lead.(563, [[0,72,4],[5,69,4]], 0.056);
// A small E/A afterimage continues toward the second track's opening.
lead.(603, [[0,76,4],[5,74,4],[10,72,4],[15,69,5],[22,76,5],[29,69,6]], 0.044, 0.08);
[244.5, 282.5, 334.5, 366.5, 430.5, 518.5, 558.5].do { |at, index|
    ~swiLampCell.do { |n|
        if(overlapsVoice.(at + n[0], n[2]).not) {
            add.(\piano, at + n[0], n[1], n[2] + 1, if(index < 2, 0.064, 0.044),
                -0.1, 0.42, 1.6);
        };
    };
};
~swiTonalEvents = events.asArray.sort { |a,b| a[\beat] < b[\beat] };
)
