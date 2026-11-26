// The lead keeps its wide register. A quieter same-pitch-class voice supplies
// body on the held notes and on selected high attacks in the octave run.
(
var lead = (thisProcess.nowExecutingPath.dirname +/+ "crossed-hooks-lead.scd").load;
var rounder, support;

rounder = lead.collect { |note|
    var voiced = note.copy;
    var colorShift = if(note[1] >= 1.2) { 0.10 } { 0.065 };
    voiced[7] = note[7].collect { |point|
        var touch = point.copy;
        touch[3] = point[3] - colorShift;
        touch
    };
    voiced
};

support = lead.select { |note|
    (note[1] >= 1.2) or: { note[0].inclusivelyBetween(16, 32) and: { note[2] >= 78 } }
}.collect { |note|
    var onset = note[0], gate = note[1], midi = note[2], pan = note[4], amp = note[5];
    var bodyPitch = 56 + ((midi - 56) % 12);
    var held = gate >= 1.2;
    var bodyPan = (pan * -0.32) - 0.08;
    if(held) {
        [onset, gate, bodyPitch, 3, bodyPan, amp * 0.68, 0.062,
            [[0, 0, 0.56, 0.24, 0.08], [gate * 0.38, 0, 0.69, 0.34, 0.12],
                [gate * 0.82, 0, 0.50, 0.26, 0.08]], 0.235, 0.04]
    } {
        [onset, gate, bodyPitch, 0, bodyPan, amp * 0.55, 0.032,
            [[0, 0, 0.66, 0.30, 0.11]], 0.104, 0.03]
    }
};

rounder ++ support
)
