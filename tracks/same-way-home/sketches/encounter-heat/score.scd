// Same Way Home — the crowded encounter. Evaluate for bars 59–68.
// The Suspended Strings entry supplies SWS_SCORE_OSC, SWS_START_BAR and SWS_BARS.
(
var directory = thisProcess.nowExecutingPath.dirname, saved = ~swhReflectionArrange;
var measured = (directory.dirname +/+ "encounter-pulse/phrase.scd").load;
var addLine = { |original|
    var notes = measured.(original).as(List);
    // Each gesture leaps a fourth and folds down a minor third. One hand
    // holds the bar while these three-note accents travel through it.
    var run = { |start, spacing, roots, level, decay, side|
        roots.do { |root, cell|
            [0, 5, 2].do { |interval, stroke|
                var at = start + (((cell * 3) + stroke) * spacing);
                var accent = stroke == 0;
                notes.add((beat: at, pitch: root + interval,
                    strength: level * [1, 0.79, 0.88][stroke],
                    decay: decay * if(accent, 1.18, 1),
                    pan: side + (stroke * 0.045),
                    color: if(accent, 0.87, 0.70),
                    send: if(stroke == 2, 0.48, 0.28)));
            }
        }
    };

    // D–G–E calls from above and its octave answers from below.
    run.(240.25, 0.5, [74], 0.68, 0.72, 0.21);
    run.(242.25, 0.5, [62], 0.57, 0.66, -0.22);
    // The upper line crowds into triplets. The E-flat cell rubs against
    // the fixed F-major figure and falls back into D.
    run.(244.125, 1/3, [74,75], 0.78, 0.63, 0.23);
    run.(246.25, 0.25, [63,62], 0.65, 0.50, -0.26);
    run.(248.125, 0.25, [74,75,76,75], 0.85, 0.57, 0.26);
    run.(251.125, 0.25, [72,74], 0.79, 0.53, -0.21);
    // Six strokes per beat push above the arpeggio, then the last G-sharp
    // slips into the held A. Leave a gap before that attack.
    run.(252.625, 1/6, [77,79], 0.92, 0.51, 0.18);
    run.(253.75, 1/6, [79,78], 0.95, 0.42, 0.24);

    // A quiet reply over B-flat leaves the high A's release exposed.
    run.(264.25, 0.5, [72], 0.53, 0.63, -0.19);
    run.(266.25, 0.5, [65], 0.48, 0.70, 0.14);
    notes.asArray.sort { |a,b| a[\beat] < b[\beat] }
};
{
    ~swhReflectionArrange = addLine;
    (directory.dirname +/+ "suspended-strings/score.scd").load;
}.protect { ~swhReflectionArrange = saved };
)
