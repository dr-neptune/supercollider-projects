// Two phrases run across the 4/4 bar lines. The left voice answers every three
// eighth notes; the right voice enters later and swells every five eighth notes.
// Onsets and holds are in quarter-note beats. Release times are in seconds.
(
var leftVoicings, rightVoicings, commonVoicings, left, right;

// Chord order follows the bass: Eadd9, Badd9/D#, C#m7, Aadd9.
leftVoicings = [[68, 66, 71], [66, 71, 63], [64, 68, 71], [64, 69, 73]];
rightVoicings = [[71, 76], [75, 78], [76, 80], [76, 81]];
// Late swells use tones present in both chords so the release can cross the bar.
commonVoicings = [[71, 78], [71, 73], [71, 76], [71, 76]];

left = 25.collect { |index|
    var beat = 4.75 + (index * 1.5);
    var voicing = leftVoicings.wrapAt((beat / 4).floor.asInteger);
    var hold = [0.27, 0.19, 0.36].wrapAt(index);
    var amp = [0.141, 0.103, 0.124].wrapAt(index);
    [beat, hold, voicing.wrapAt(index), 0, -0.40, amp, 0.025,
        [[0, 0, 0.62, 0.36, 0.12]], 0.145, 0.03]
};

right = List.new;
11.do { |index|
    var beat = 16.5 + (index * 2.5);
    var chord = (beat / 4).floor.asInteger;
    var voicing = if((beat % 4) >= 2.5) { commonVoicings.wrapAt(chord) } {
        rightVoicings.wrapAt(chord)
    };
    var hold = [1.08, 0.78, 1.18, 0.92].wrapAt(index);
    var amp = [0.139, 0.116, 0.127, 0.117].wrapAt(index);
    var pitch = voicing.wrapAt((index + 1).div(2));
    right.add([beat, hold, pitch, 0, 0.43, amp, 0.071,
        [[0, 0, 0.46, 0.21, 0.10], [hold * 0.52, 0, 0.62, 0.31, 0.15]], 0.37, 0.05]);
    if((index == 3) or: { index == 7 }) {
        right.add([beat, hold * 0.78, voicing.detect { |tone| tone != pitch }, 0, 0.59, 0.085, 0.085,
            [[0, 0, 0.49, 0.24, 0.10]], 0.32, 0.05]);
    };
};

left ++ right.asArray
)
