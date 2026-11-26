// A leap of a fifth and a falling answer remain audible as the inside of the phrase fills in.
(
var notes = List.new, colours, paletteAt, strike, turn, strand, reflected, arrival;
// Lower hand, hinge, first accent, upper accent, falling answer, last step.
colours = (
    f9: [57, 64, 72, 79, 76, 74], fClose: [57, 64, 72, 79, 76, 74],
    f69: [57, 62, 72, 79, 74, 69], bb: [58, 65, 74, 81, 77, 76],
    bbClose: [57, 65, 74, 81, 77, 74], c69: [55, 64, 72, 79, 76, 74],
    cClose: [55, 64, 72, 79, 76, 74], sus: [55, 65, 72, 79, 77, 74],
    common: [57, 64, 69, 76, 69, 64]
);
paletteAt = { |beat|
    var span = ~swiChordSpans.detect { |row|
        (row[\beat] <= beat) and: {beat < (row[\beat] + row[\duration])}
    };
    colours[span[\name]]
};
strike = { |beat, pitch, strength, decay, pan, colour, send|
    notes.add((beat: beat, pitch: pitch, strength: strength, decay: decay,
        pan: pan, color: colour, send: send))
};
// The two hands pick out a 3 + 2 + 2 eighth-note turn. Its downbeat walks
// across the four-beat bar. Keep the inner picks short and the accents ringing.
turn = { |start, detail, level, width|
    var play = { |offset, degree, weight, decay, pan, colour, send|
        var beat = start + offset;
        strike.(beat, paletteAt.(beat)[degree], weight * level, decay, pan * width, colour, send)
    };
    play.(0, 2, 0.93, 1.34, -0.12, 0.56, 0.42);
    if(detail >= 2) { play.(0.5, 0, 0.46, 0.58, 0.44, 0.22, 0.31) };
    if(detail >= 3) { play.(1, 1, 0.59, 0.76, -0.36, 0.37, 0.62) };
    play.(1.5, 3, 1, 1.57, 0.12, 0.63, 0.44);
    if(detail >= 1) { play.(2.5, 4, 0.85, 1.18, -0.10, 0.48, 0.37) };
    if(detail >= 4) { play.(3, 5, 0.59, 0.85, 0.32, 0.40, 0.56) };
};
strand = { |start, growth, level, width|
    growth.do { |detail, index| turn.(start + (3.5 * index), detail, level, width) }
};
// A lower answer picks up the upper notes in reverse order and at half speed.
reflected = { |start, level, width|
    [[0,4,0.94],[2,3,0.74],[5,2,1]].do { |row|
        var at = start + row[0];
        strike.(at, paletteAt.(at)[row[1]] - 12, level * row[2],
            1.72, width * 0.38, 0.26, 0.68)
    }
};
arrival = { |beat, pitch, level, decay|
    strike.(beat, pitch, level, decay, 0.02, 0.60, 0.62)
};

// Sparse opening. Leave the last step of the melody open for the encounter.
strand.(8.5, [0], 0.65, 0.65);
strand.(23, [0,1], 0.66, 0.70);
reflected.(39, 0.42, 0.80);
strand.(51, [1], 0.69, 0.70);

// First walk. The listener hears the same accents as the gaps acquire notes.
strand.(65.5, [1,2,3], 0.79, 0.90);
reflected.(84.5, 0.53, 0.90);
strand.(96.5, [1,3,2], 0.81, 0.90);
strand.(123.5, [2,3,4,1], 0.80, 1.0);
reflected.(135.75, 0.55, 0.88);
strand.(148.5, [1,3,4,4], 0.84, 1);
strand.(174.5, [1,2,4], 0.82, 0.94);
reflected.(196, 0.56, 0.88);
strand.(208.5, [3,2,0], 0.77, 0.78);

// The two hands draw together under the lamp. The high A first rings on
// its own at beat 255. The B-flat harmony catches its falling reflection.
strike.(233, 72, 0.68, 1.62, -0.04, 0.43, 0.30);
strand.(237.5, [0,1,2,3,4], 0.80, 0.54);
arrival.(255, 81, 0.97, 2.65);
strike.(258.5, 76, 0.58, 1.65, 0.13, 0.37, 0.55);
strike.(261.5, 72, 0.52, 1.55, -0.12, 0.28, 0.50);
reflected.(264, 0.69, 0.55);
strand.(278, [0,1], 0.70, 0.64);
reflected.(292, 0.54, 0.76);
strand.(305, [1,2,1], 0.78, 0.82);

// On the changed walk the bass gets first claim on the downbeat. The lower
// hand starts answering during the upper strand, on the uncovered half-beats.
strand.(327.5, [2,3], 0.80, 0.94);
strand.(345, [1,3,4], 0.84, 1);
reflected.(351.75, 0.48, 1);
strand.(362.5, [3,4,1], 0.86, 1);
strand.(388, [0,2], 0.76, 0.82);
strand.(400.5, [2,4,4,1], 0.85, 1);
reflected.(407.25, 0.51, 1);
strand.(423.5, [1,3,4], 0.85, 1);
reflected.(434.75, 0.55, 1);
strand.(452, [4,3,2,0], 0.83, 0.90);
reflected.(469.5, 0.50, 0.85);

// The last long climb reaches middle C's second octave once. Clear the
// bar before it so the percussion flourish can lift directly into the note.
strand.(487.5, [1,2,3,4], 0.88, 0.96);
reflected.(495.25, 0.48, 1);
strand.(504.5, [2,3,4], 0.91, 1);
arrival.(516, 81, 0.88, 1.88);
arrival.(520, 84, 1, 2.85);
strike.(525, 79, 0.76, 1.87, 0.14, 0.47, 0.62);
strike.(528.5, 74, 0.70, 1.77, -0.1, 0.41, 0.51);
reflected.(537, 0.59, 0.92);

// Unthread the arpeggio. Only the interval and its grain trail reach the door.
strand.(552.5, [3,2,1], 0.77, 0.84);
reflected.(572, 0.57, 0.78);
strand.(582.5, [1,0], 0.67, 0.70);
strand.(600.5, [0], 0.62, 0.62);
reflected.(610, 0.44, 0.68);
strand.(619, [0], 0.64, 0.62);
strike.(628, 69, 0.60, 2.35, -0.08, 0.35, 0.62);
strike.(633.5, 64, 0.41, 2.12, 0.16, 0.24, 0.65);
~swhReflectionNotes = notes.asArray.sort { |a, b| a[\beat] < b[\beat] };
)
