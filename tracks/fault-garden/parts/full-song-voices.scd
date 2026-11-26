// All sections share one beat grid and one room. Section parts are in local beats.
(
var parts = thisProcess.nowExecutingPath.dirname;
var transitions = (parts +/+ "full-song-transitions.scd").load;
var bassFeature = (parts +/+ "full-song-bass-feature.scd").load;
var approvedHook = (parts +/+ "crossed-hooks-minor-turn-voices.scd").load;
var bass = (parts +/+ "crossed-hooks-articulated-bass.scd").load;
var lead = (parts +/+ "crossed-hooks-mid-lead.scd").load;
var meter = (parts +/+ "crossed-hooks-harmony.scd").load;
var bed = (parts +/+ "held-chorus-backing.scd").load.value(true, bass);
var startAt, secondHook, finalHook, closingBed, closingLead;

startAt = { |section, beat|
    section.collect { |note|
        var placed = note.copy;
        placed[0] = note[0] + beat;
        placed
    }
};

// The right-hand five-eighths line keeps its phase, with its first three
// pulses omitted so the second hook opens with more space down the middle.
secondHook = bed ++ lead ++ meter.select { |note| (note[4] < 0) or: { note[0] >= 24 } };

// On the last return, sustained notes lean further into the reed as they swell.
finalHook = bed ++ meter ++ lead.collect { |note|
    var voiced = note.copy;
    if(note[1] >= 1.2) {
        voiced[5] = note[5] * 1.06;
        voiced[7] = note[7].collect { |point|
            [point[0], point[1], (point[2] + 0.055).min(1), point[3] + 0.08, point[4]]
        };
    };
    voiced
};

// Borrow the final four bars of bass and voicings, including the exact C#-to-C
// gesture, and write a new answer over them. B and the chord pickup start early.
closingBed = startAt.(
    (parts +/+ "crossed-hooks-minor-turn.scd").load.value(bed)
        .select { |note| note[0] >= 31.76 }, -32);

// [beat, hold, MIDI pitch, pan, amp]. Leave the bass's octave on beat 2
// exposed, then answer it higher. The final held A leaves the inner C audible.
closingLead = [
    [0.54, 0.18, 68, -0.04, 0.21], [1.50, 1.03, 83,  0.16, 0.21],
    [2.67, 0.17, 68, -0.21, 0.18], [3.51, 0.33, 76,  0.20, 0.20],
    [4.46, 0.16, 66,  0.00, 0.22], [5.41, 0.75, 71,  0.12, 0.22],
    [6.40, 0.16, 85,  0.23, 0.18], [6.68, 0.16, 78, -0.25, 0.18],
    [7.08, 0.32, 71,  0.08, 0.21],
    [8.49, 0.13, 56, -0.17, 0.19], [8.74, 0.16, 80,  0.24, 0.19],
    [9.53, 0.19, 83, -0.16, 0.18], [10.20, 1.24, 88, 0.10, 0.20],
    [10.26, 0.99, 64, -0.15, 0.12], [11.50, 0.17, 68, -0.20, 0.19],
    [12.40, 0.37, 71,  0.04, 0.21], [13.17, 0.16, 73, 0.18, 0.20],
    [14.00, 1.73, 69,  0.04, 0.23], [14.46, 0.16, 76, -0.18, 0.18]
].collect { |tone|
    var onset, hold, pitch, pan, amp, held;
    # onset, hold, pitch, pan, amp = tone;
    held = hold >= 0.75;
    [onset, hold, pitch, 0, pan, amp, if(held, 0.047, 0.019),
        [[0, 0, 0.66, 0.43, 0.11], [hold * 0.55, 0, 0.54, 0.35, 0.12]],
        if(held, 0.32, 0.09), 0.036]
};

transitions[\intro]
    ++ startAt.(approvedHook, 32)
    ++ startAt.(bassFeature, 80)
    ++ startAt.(secondHook, 144)
    ++ startAt.(transitions[\breakdown], 192)
    ++ startAt.(transitions[\rebuild], 224)
    ++ startAt.(finalHook, 256)
    ++ startAt.(closingBed ++ closingLead, 304)
    ++ startAt.(transitions[\outro], 320)
)
