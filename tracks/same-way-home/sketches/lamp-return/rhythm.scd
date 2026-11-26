// The walk leaves a slot for the lamp. After the encounter, the kit learns its answer.
(
var directory = thisProcess.nowExecutingPath.dirname;
var events = List.new, source, kit = [\kick, \snare, \hat, \ghost];
var add, drum, cut, cell, walk, answer, covered, merged;
(directory.dirname +/+ "footwork-dub/rhythm.scd").load;
source = ~swtRhythm;
covered = { |beat, duration| ~swiVocalWindows.any { |w|
    beat < (w[1] + 2) and: {(beat + duration) > (w[0] - 2)}
} };
add = { |event| if(event[\beat] < 636) {events.add(event)} };
drum = { |kind, beat, amp, seconds = 0.2, pan = 0, wet = 0.12|
    add.((kind: kind, beat: beat, duration: seconds * 156 / 60,
        amp: amp, pan: pan, wet: wet, rate: 1));
};
cut = { |beat, position = 6.2, seconds = 0.16, amp = 0.42, shift = 0, wet = 0.36|
    var duration = seconds * 156 / 60;
    if(covered.(beat, duration).not) {
        add.((kind: \chop, beat: beat, duration: duration, sample: 0,
            position: position, amp: amp, pan: -0.12, wet: wet, rate: shift.midiratio));
    };
};
cell = { |bar, variant = 0, gain = 1|
    var starts = [24, 32, 40, 56, 64, 72, 80];
    var first = starts.wrapAt(variant), base = bar * 4;
    source.select { |e| kit.includes(e[\kind]) and: {
        e[\beat] >= first and: {e[\beat] < (first + 8)}
    }}.do { |e|
        var note = e.copy, relative = e[\beat] - first;
        // A recurring second-bar gap makes the lamp answer part of the pulse.
        if(relative < 4 or: {relative >= 6}) {
            note[\beat] = base + relative;
            note[\duration] = e[\duration] * 156 / 60;
            note[\amp] = e[\amp] * gain;
            add.(note);
        };
    };
};
walk = { |beat, amp = 0.28|
    [0, 0.75, 1.5].do { |offset, i|
        drum.(\kick, beat + offset, amp * [1,0.78,0.90][i], 0.22, 0, 0.03);
    };
};
answer = { |beat, strength = 1|
    [0, 1.5, 3.5].do { |offset, i|
        drum.([\ghost, \hat, \snare][i], beat + offset,
            [0.046,0.067,0.16][i] * strength, [0.08,0.13,0.28][i],
            [-0.15,0.15,0][i], 0.32);
    };
};
walk.(4, 0.18); walk.(64,0.25);
drum.(\hat, 66.5, 0.06, 0.06, 0.2);
// Reciprocal ritual: each larger phrase repeats the same pause and reply.
Array.series(20,16,2).do { |bar,i| cell.(bar, i, 0.93 + ((i % 3) * 0.02)) };
[72,104,144,176,208].do { |beat|
    walk.(beat,0.31);
    cut.(beat + 2.75, 2.5, 0.10, 0.42);
    cut.(beat + 3.5, 6.2, 0.18, 0.41, 7, 0.45);
};
// The last familiar cell stops. A reply arrives in the preserved empty slot.
walk.(224,0.28); drum.(\snare,226,0.16,0.26,-0.05,0.35);
walk.(236,0.20);
// The centre has breathing and small gestures rather than another full groove.
drum.(\ghost, 249, 0.030, 0.07, -0.05, 0.08);
drum.(\hat, 280.5, 0.043, 0.13, 0.05, 0.08);
answer.(292.5,0.75); walk.(300,0.23); answer.(308.5,0.90);
walk.(316,0.29);
// Changed return. The reply's 0 / 1.5 / 3.5 spacing enters every second bar.
Array.series(28,80,2).do { |bar,i|
    cell.(bar, [3,4,1,5,0,6,2].wrapAt(i), 0.97);
    answer.((bar * 4) + 4.5, if(i < 12,0.78,0.94));
    if(i % 4 == 1) { cut.((bar * 4) + 2.5,6.2,0.15,0.36,7,0.44) };
};
// A four-bar turn within the same momentum changes where the accents land.
events = events.reject { |e| kit.includes(e[\kind]) and: {
    e[\beat] >= 416 and: {e[\beat] < 432}
}};
[416,420.5,425,428].do { |beat| walk.(beat,0.27) };
answer.(418.5,0.85); answer.(426.5,0.9);
// Final recognition opens out. The continuing walk outlasts the last sung line.
Array.series(6,136,2).do { |bar,i| cell.(bar,[3,6,4].wrapAt(i),0.87) };
[560.5,568.5].do { |beat| answer.(beat,0.75) };
[592,600,608,616,624,632].do { |beat,i|
    drum.(\kick,beat,0.25 - (i * 0.014),0.22,0,0.03);
    drum.(\hat,beat+1.5,0.065 - (i * 0.004),0.11,0.12,0.12);
    if(i < 4) {drum.(\snare,beat+3.5,0.12 - (i*0.01),0.25,-0.03,0.22)};
};
// Shared accents use one hit, retaining the stronger articulation and send.
merged = Dictionary.new;
events.do { |event|
    var key = event[\kind].asString ++ ":" ++ event[\beat].round(0.000001).asString;
    var existing = merged[key];
    if(existing.isNil) { merged[key] = event } {
        existing[\amp] = existing[\amp].max(event[\amp]);
        existing[\wet] = existing[\wet].max(event[\wet]);
    };
};
~swiRhythmEvents = merged.values.asArray.sort { |a,b| a[\beat] < b[\beat] };
)
