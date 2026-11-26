// Same Way Home — a measured run into the held A. Evaluate the saved file for bars 59–68.
// The Suspended Strings entry also supplies SWS_SCORE_OSC, SWS_START_BAR and SWS_BARS.
(
var directory = thisProcess.nowExecutingPath.dirname, saved = ~swhReflectionArrange;
var arrange = { |previous|
    var first = 232, last = 272, highA = 255;
    var notes = previous.reject { |n|
        n[\beat] >= first and: { n[\beat] < last } and: { n[\beat] != highA }
    }.as(List);
    // Eighth-note slots. The gaps open and close around accents at 0, 3 and 6.
    // F–A–C is the lower hand. C, E and G progressively open the upper register.
    // Beat 255 is left empty for the inherited high A and its tape-string tail.
    var bars = [
        [nil,nil,nil,nil, nil,nil,60,64],
        [65,69,nil,72, nil,69,72,nil],
        [65,69,72,76, nil,69,72,nil],
        [65,69,72,76, 72,69,76,nil],
        [65,69,72,76, 72,76,79,76],
        [65,69,72,76, 77,79,nil,nil],

        // Leave the arrival clear, then return below it. A and C step to B-flat and D
        // around the same F on the downbeat as the underlying inner voices change.
        [nil,nil,nil,nil, 65,69,72,nil],
        [65,69,nil,72, nil,69,72,nil],
        [65,70,74,77, 74,70,74,nil],
        [65,70,nil,74, nil,nil,65,nil]
    ];
    var accents = [0.77,0.50,0.55,0.84, 0.49,0.57,0.85,0.52];
    var decays  = [0.83,0.52,0.58,1.03, 0.56,0.60,1.15,0.54];
    var gains   = [0.78,0.91,0.94,0.97, 1.0,1.0,0.65,0.72,0.79,0.67];
    bars.do { |bar, index|
        bar.do { |pitch, slot|
            if(pitch.notNil) {
                var accent = [0,3,6].includes(slot);
                notes.add((beat: first + (index * 4) + (slot * 0.5), pitch: pitch,
                    strength: accents[slot] * gains[index], decay: decays[slot],
                    color: if(accent,0.5,0.34), send: if(accent,0.37,0.24),
                    pan: if(slot == 0, -0.10, if(accent,0.06,-0.03))));
            }
        }
    };
    notes.asArray.sort { |a,b| a[\beat] < b[\beat] }
};
{
    ~swhReflectionArrange = arrange;
    (directory.dirname +/+ "suspended-strings/score.scd").load;
}.protect { ~swhReflectionArrange = saved };
)
