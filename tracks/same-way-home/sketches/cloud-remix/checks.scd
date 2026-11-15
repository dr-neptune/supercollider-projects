// Language-only contracts for the full cloud arrangement and its passage exporter.
// The render harness supplies SWF_TEST_SCORE when checking a frozen take.
(
var directory = thisProcess.nowExecutingPath.dirname;
var path = "SWF_TEST_SCORE".getenv ? (directory +/+ "score.scd");
var failures = 0, assertions = 0, check, finite, control, canonical;
var events, original, bass, lead, expectedLead, expectedBass, retainedNames;
var full, reference, normalized, bassNode, masterNode, spaceNode, crossNote, passage;
var sourceFields, notes, noteRows, stopRows, onset, expectedEnd, rejection, duration;

check = { |condition, label|
    assertions = assertions + 1;
    if(condition != true) { failures = failures + 1; ("SWF_CHECK_FAILED " ++ label).postln };
};
finite = { |value|
    value.isNumber and: {value.isNaN.not and: {value.abs < 1e9}}
};
control = { |message, key|
    var index = message.indexOf(key);
    if(index.notNil) {message[index + 1]} {nil}
};
sourceFields = [\kind, \beat, \duration, \pitch, \amp, \pan, \attack, \release,
    \wet, \cutoff, \sample, \position, \rate, \sourceMidi, \seed, \color];
canonical = { |collection|
    collection.collect { |event| sourceFields.collect { |key| event[key] }.asCompileString }
        .sort.join("\n")
};

try {
    ~swfSetupOnly = true;
    path.load;
    events = ~swfAllEvents ? ~swfEvents;
    original = ~swrAllEvents;
    if(events.isNil or: {original.isNil or: {~swfMakeScore.isNil}}) {
        Error("Full score must export events, baseline events and its score builder").throw
    };
    check.(~swfBpm == 116, "116 BPM");
    check.(~swfBars == 128, "128 bars");
    check.(~swfFiles.size == 5, "five source buffers");
    check.(events.isArray and: {events.notEmpty}, "populated event array");
    check.(~swfSections.size == 12, "twelve retained sections");
    ~swfSections.do { |section, index|
        check.(section[\first] < section[\last], "positive section length");
        check.(section[\first] == if(index == 0) {0} {~swfSections[index - 1][\last]},
            "continuous section boundaries");
        [\wet, \echo, \padLevel, \width].do { |key|
            check.(finite.(section[key]) and: {section[key].inclusivelyBetween(0, 1.2)},
                "bounded section control " ++ key);
        };
    };
    check.(~swfSections.last[\last] == 128, "final section reaches bar 128");

    events.do { |event, index|
        check.([\lead, \bass, \pad, \piano, \vocal, \grain, \kick, \snare,
            \hat, \ghost, \zap].includes(event[\kind]), "known event kind");
        event.values.do { |value|
            if(value.isNumber) {check.(finite.(value), "finite numeric event field")};
        };
        check.(finite.(event[\beat]) and: {event[\beat] >= 0 and: {event[\beat] < 512}},
            "event begins within form");
        check.(finite.(event[\duration]) and: {event[\duration] > 0}, "positive event duration");
        check.(finite.(event[\amp]) and: {event[\amp].inclusivelyBetween(0, 1)},
            "bounded event amplitude");
        check.(finite.(event[\pan] ? 0) and: {(event[\pan] ? 0).inclusivelyBetween(-1, 1)},
            "bounded event pan");
        if(event[\pitch].notNil) {
            check.(finite.(event[\pitch]) and: {event[\pitch].inclusivelyBetween(0, 127)},
                "bounded MIDI pitch");
        };
        if(index > 0) {check.(event[\beat] >= events[index - 1][\beat], "chronological events")};
    };

    bass = events.select { |event| event[\kind] == \bass };
    lead = events.select { |event| event[\kind] == \lead };
    check.(bass.notEmpty and: {lead.notEmpty}, "bass and melody populated");
    check.(bass.collect { |event| event[\beat] }.asSet.size == bass.size,
        "unique monophonic bass onsets");
    (bass ++ lead).do { |event|
        check.([0, 2, 4, 5, 7, 9, 10].includes(event[\pitch] % 12),
            "melody and bass remain in D natural minor and relative F");
        check.((event[\beat] + event[\duration]) <= 512.000001,
            "new held note ends within form");
    };
    bass.do { |event, index|
        if(index < (bass.size - 1)) {
            check.((event[\beat] + event[\duration]) <= (bass[index + 1][\beat] + 0.000001),
                "bass durations do not overlap subsequent notes");
        };
    };

    expectedBass = [[32, 38], [38, 33], [40, 34], [46, 41], [48, 31],
        [55, 38], [60, 41], [64, 38], [71, 33], [75, 38]];
    expectedLead = [
        [32,69,3.6,0.075], [35,76,2.7,0.065], [37.2,74,3.0,0.070],
        [40,77,3.6,0.075], [43,76,3.2,0.065], [46,74,2.8,0.0575],
        [51.05,77,2.5,0.030], [54.05,74,4.5,0.028],
        [64.05,69,3.0,0.032], [67.05,76,2.8,0.030], [70.05,74,5.0,0.029]
    ];
    notes = bass.select { |event| event[\beat] >= 32 and: {event[\beat] < 80} };
    check.(notes.size == expectedBass.size, "approved bass phrase count");
    expectedBass.do { |row|
        var event = notes.detect { |note| (note[\beat] - row[0]).abs < 0.000001 };
        check.(event.notNil, "approved bass onset " ++ row[0]);
        if(event.notNil) {
            check.(event[\pitch] == row[1] and: {(event[\amp] - 0.10).abs < 0.000001},
                "approved bass pitch and level");
        };
    };
    notes = lead.select { |event| event[\beat] >= 32 and: {event[\beat] < 80} };
    check.(notes.size == expectedLead.size, "approved lead phrase count");
    expectedLead.do { |row|
        var event = notes.detect { |note| (note[\beat] - row[0]).abs < 0.000001 };
        check.(event.notNil, "approved lead onset " ++ row[0]);
        if(event.notNil) {
            check.(event[\pitch] == row[1], "approved lead pitch");
            check.((event[\duration] - row[2]).abs < 0.000001, "approved lead hold");
            check.((event[\amp] - row[3]).abs < 0.000001, "approved lead level");
            [\pan, \wet, \attack, \release, \cutoff, \color].do { |key, index|
                check.(finite.(event[key]) and: {
                    (event[key] - [-0.05, 0.92, 0.015, 1.8, 6200, 0][index]).abs < 0.000001
                }, "approved lead control " ++ key);
            };
        };
    };
    check.(canonical.(events.reject { |event| [\lead, \bass].includes(event[\kind]) })
        == canonical.(original.reject { |event| [\lead, \bass].includes(event[\kind]) }),
        "all retained source events match the previous full arrangement");

    duration = 0.12 + (512 * 60 / 116) + 12;
    full = ~swfMakeScore.(0, 128, 64, 9000);
    reference = ~swrMakeScore.(0, 128, 64, 9000);
    check.((full.endTime - duration).abs < 0.000001, "full duration includes complete release");
    full.score.do { |row|
        check.(finite.(row[0]) and: {row[0] >= 0 and: {row[0] <= duration}},
            "finite bounded OSC timestamp");
    };
    retainedNames = [\swrPad, \swrPiano, \swrVocal, \swrGrain, \swhCircuitKick,
        \swhCircuitSnare, \swhCircuitHat, \swhCircuitGhost, \swhCircuitZap];
    normalized = { |score|
        score.score.select { |row| row[1][0] == \s_new and: {retainedNames.includes(row[1][1])} }
            .collect { |row| [row[0], row[1][1], row[1].copyRange(3, row[1].size - 1)].asCompileString }
            .sort.join("\n")
    };
    check.(normalized.(full) == normalized.(reference),
        "retained OSC parameters match, including drum colour");
    bassNode = full.score.detect { |row| row[1][0] == \s_new and: {row[1][1] == \swfBass} };
    spaceNode = full.score.detect { |row| row[1][0] == \s_new and: {row[1][1] == \swfSpace} };
    masterNode = full.score.detect { |row| row[1][0] == \s_new and: {row[1][1] == \swrMaster} };
    check.(bassNode.notNil and: {spaceNode.notNil and: {masterNode.notNil}},
        "cloud bass, effects and master are present");
    if(bassNode.notNil) {
        check.(control.(bassNode[1], \out) == 64 and: {control.(bassNode[1], \amp) == 0},
            "bass starts silent on the requested mix bus");
        noteRows = full.score.select { |row|
            row[1][0] == \n_set and: {row[1][1] == bassNode[1][2] and: {row[1].includes(\freq)}}
        };
        check.(noteRows.size == bass.size, "every written bass note is scheduled");
        stopRows = full.score.select { |row|
            row[1][0] == \n_set and: {row[1][1] == bassNode[1][2] and: {control.(row[1], \amp) == 0}}
        };
        expectedEnd = 0.12 + ((bass.last[\beat] + bass.last[\duration]) * 60 / 116);
        check.(stopRows.any { |row| (row[0] - expectedEnd).abs < 0.000001 },
            "last bass note releases at its written ending");
    };
    if(spaceNode.notNil) {
        check.(control.(spaceNode[1], \in) == 66 and: {
            control.(spaceNode[1], \sidechain) == 64 and: {control.(spaceNode[1], \out) == 64}
        }, "cloud effects use the requested send and mix buses");
    };
    if(masterNode.notNil) {
        check.(control.(masterNode[1], \in) == 64 and: {control.(masterNode[1], \out) == 0},
            "master connects mix bus to stereo output");
    };
    full.score.select { |row| row[1][0] == \s_new and: {row[1][1] == \swfLead} }.do { |row|
        check.(control.(row[1], \out) == 64 and: {control.(row[1], \sendBus) == 66},
            "lead uses requested dry and effects buses");
    };

    crossNote = bass.detect { |event|
        var nextBar = (event[\beat] / 4).floor + 1;
        (nextBar * 4) < (event[\beat] + event[\duration])
    };
    check.(crossNote.notNil, "a bass note sustains across a bar boundary");
    if(crossNote.notNil) {
        onset = (crossNote[\beat] / 4).floor + 1;
        passage = ~swfMakeScore.(onset, 1, 64, 9000);
        bassNode = passage.score.detect { |row| row[1][0] == \s_new and: {row[1][1] == \swfBass} };
        if(bassNode.notNil) {
            check.(passage.score.any { |row|
                (row[0] - 0.12).abs < 0.000001 and: {row[1][0] == \n_set and: {
                    row[1][1] == bassNode[1][2] and: {row[1].includes(\freq) and: {
                        (control.(row[1], \freq) - crossNote[\pitch].midicps).abs < 0.000001
                    }}
                }}
            }, "passage reconstructs the already-held bass note");
        };
        check.((passage.endTime - (0.12 + (4 * 60 / 116) + 12)).abs < 0.000001,
            "one-bar passage duration");
    };
    [[-1,1], [128,1], [0,0], [0.5,1], [0,1.5], [120,9], [0,-1]].do { |range|
        rejection = false;
        try {~swfMakeScore.(range[0], range[1])} {rejection = true};
        check.(rejection, "invalid passage rejected " ++ range);
    };
} { |error|
    failures = failures + 1;
    error.reportError;
};

if(failures == 0) {
    ["SWF_CHECKS_PASSED", assertions].postln;
} {
    ["SWF_CHECKS_FAILED", failures, assertions].postln;
};
failures.min(1).exit;
)
