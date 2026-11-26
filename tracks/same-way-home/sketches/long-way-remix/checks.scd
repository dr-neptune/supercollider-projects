// Language-only checks for the Long Way arrangement. Audio checks live in the score harness.
(
var directory = thisProcess.nowExecutingPath.dirname;
var fail = { |message| 1.exit; Error("FAIL " ++ message).throw };
var check = { |condition, message| if(condition.not) { fail.(message) } };
var firstPass, kinds, pitched, bass, kicks, windows;

try {
check.(File.exists(directory +/+ "form.scd"), "form.scd exists");
(directory +/+ "form.scd").load;
check.(~swrBpm == 116, "116 BPM");
check.(~swrBars == 128, "128 bars");
check.(~swrSections.isArray and: { ~swrSections.size == 12 }, "twelve sections");
check.(~swrEvents.isArray and: { ~swrEvents.size > 500 }, "event array is populated");

~swrSections.do { |section, index|
    check.(section[\first] < section[\last], "positive section length");
    check.(section[\first] == if(index == 0, { 0 }, { ~swrSections[index - 1][\last] }), "continuous sections");
    [\wet, \echo, \padLevel, \width].do { |key|
        check.(section[key].isNumber and: { section[key].inclusivelyBetween(0, 1) }, "section control " ++ key);
    };
};
check.(~swrSections.last[\last] == 128, "form ends at bar 128");

kinds = [\lead, \piano, \pad, \bass, \kick, \snare, \hat, \ghost, \zap];
~swrEvents.do { |event, index|
    check.(kinds.includes(event.kind), "known kind");
    [\beat, \duration, \pitch, \amp, \pan].do { |key|
        check.(event[key].isNumber and: { event[key].isNaN.not }, "numeric event field " ++ key);
    };
    check.(event.beat.inclusivelyBetween(0, 511.999), "event beat in form");
    check.((event.duration > 0) and: { event.duration <= 32 }, "positive bounded duration");
    check.(event.pitch.inclusivelyBetween(0, 127), "MIDI pitch");
    check.((event.amp > 0) and: { event.amp <= 0.5 }, "bounded amplitude");
    check.(event.pan.inclusivelyBetween(-1, 1), "bounded pan");
    if(index > 0) { check.(event.beat >= ~swrEvents[index - 1].beat, "chronological events") };
};

bass = ~swrEvents.select { |event| event.kind == \bass };
kicks = ~swrEvents.select { |event| event.kind == \kick };
check.(bass.collect(_.beat).asSet.size == bass.size, "one monophonic bass onset per beat");
kicks.do { |event| check.(bass.any { |note| note.beat == event.beat }, "kick has a linked bass onset") };
check.(bass.any { |event| event.pitch == 26 }, "low D foundation");
check.(bass.every { |event| [0, 2, 4, 5, 7, 9, 10].includes(event.pitch % 12) }, "bass remains in D minor and relative F");
check.(~swrEvents.any { |event|
    [\bass, \kick, \snare, \hat, \ghost, \zap].includes(event.kind)
        and: { event.beat >= 252 } and: { event.beat < 256 }
}.not, "hinge clears the final bar before the piano middle");

windows = [[48, 76], [130, 140], [388, 400], [490, 494]];
windows.do { |window|
    check.(~swrEvents.any { |event|
        (event.kind == \lead) and: { event.beat < window[1] }
            and: { (event.beat + event.duration) > window[0] }
    }.not, "lead clears sung window " ++ window);
};

pitched = ~swrEvents.select { |event| [\lead, \piano, \pad, \bass].includes(event.kind) };
check.(pitched.last.beat <= 500, "final pitched attack by beat 500");
check.(pitched.last.pitch == 76, "final E5");
check.(bass.last.beat < 486, "bass quiet before final voice");
check.(~swrEvents.any { |event| (event.kind == \piano) and: { event.beat == 256 } and: { event.pitch == 65 } }, "middle tune begins on F4");
check.(~swrEvents.any { |event| (event.kind == \lead) and: { event.beat == 352 } and: { event.pitch == 77 } }, "middle tune returns on F5");

firstPass = ~swrEvents.asCompileString;
(directory +/+ "form.scd").load;
check.(firstPass == ~swrEvents.asCompileString, "deterministic reevaluation");
~swrSections.do { |section|
    var notes = ~swrEvents.select { |event| event.beat >= (section[\first] * 4) and: { event.beat < (section[\last] * 4) } };
    check.(notes.notEmpty, "section has material");
    (section.name ++ " | " ++ notes.size ++ " events").postln;
};
("PASS Long Way form | " ++ ~swrEvents.size ++ " events | " ++ bass.size ++ " bass onsets | " ++ kicks.size ++ " linked kicks").postln;
0.exit;
} { |error|
    error.reportError;
    1.exit;
};
)
