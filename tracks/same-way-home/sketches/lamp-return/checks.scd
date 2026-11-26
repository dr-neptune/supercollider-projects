// Language-only checks. These establish score/routing contracts, not musical acceptance.
(
var directory = thisProcess.nowExecutingPath.dirname;
var path = "SWI_TEST_SCORE".getenv ? (directory +/+ "score.scd");
var failures = 0, assertions = 0, check, finite, control, seconds = 60 / 156;
var events, bass, full, custom, customBuffers = [41, 47, 53, 59, 61, 67];
var expectedEnd, names, processors, durations, sources, cross, begin, passage;
var rejection, rows, bassNode, stops, finish, match, sampleIndex, overlap, active;
check = { |condition, label|
    assertions = assertions + 1;
    if(condition != true) { failures = failures + 1; ("SWI_CHECK_FAILED " ++ label).postln };
};
finite = { |value| value.isNumber and: {value.isNaN.not and: {value.abs < 1e9}} };
control = { |message, key|
    var index = message.indexOf(key);
    if(index.notNil) {message[index + 1]} {nil}
};
try {
    ~swiSetupOnly = true; path.load;
    events = ~swiAllEvents;
    check.(~swiBpm == 156 and: {~swiBars == 160}, "160 bars at 156 BPM");
    check.(events.isArray and: {events.notEmpty}, "populated event array");
    check.(~swiFiles.size == 6, "six source buffers");
    check.(~swiAllDefinitions.notEmpty, "synth definitions exposed");
    names = ["same-way-home-diffsinger.wav", "same-way-home-lamp-answer.wav",
        "same-way-home-swell-return.wav", "same-way-home-door-echo.wav",
        "global-piano-d5.wav", "cloud-motif-wet.wav"];
    durations = ~swiFiles.collect { |file, index|
        var sf = SoundFile.new, result;
        check.(file.basename == names[index], "sample index " ++ index);
        check.(sf.openRead(file), "sample readable " ++ file);
        result = sf.numFrames / sf.sampleRate; sf.close; result
    };
    ~swiSections.do { |section, index|
        check.(section[\first] < section[\last], "positive section length");
        check.(section[\first] == if(index == 0) {0} {~swiSections[index - 1][\last]},
            "continuous section boundaries");
        check.(finite.(section[\energy]) and: {section[\energy].inclusivelyBetween(0, 1)},
            "bounded section energy");
        check.(finite.(section[\padLevel]) and: {section[\padLevel].inclusivelyBetween(0, 1.2)},
            "bounded section pad level");
        check.(section[\focus].inclusivelyBetween(0,1), "bounded spatial focus");
        passage = ~swiMakeScore.(section[\first] + 1, 1, 64, 9000, false, nil, customBuffers);
        match = passage.score.detect { |row| row[1][0] == \s_new and: {row[1][1] == \swiPadBus} };
        check.(match.notNil and: {(control.(match[1], \level) - section[\padLevel]).abs < 0.000001},
            "passage restores section pad level " ++ section[\name]);
    };
    check.(~swiSections.last[\last] == 160, "final section reaches bar 160");
    events.do { |event, index|
        check.([\pad, \bass, \lead, \piano, \vocal, \chop, \motif,
            \kick, \snare, \hat, \ghost].includes(event[\kind]), "known event kind");
        event.values.do { |value|
            if(value.isNumber) {check.(finite.(value), "finite numeric event field")};
        };
        check.(finite.(event[\beat]) and: {event[\beat] >= 0 and: {event[\beat] < 640}},
            "event onset within 640 beats");
        check.(finite.(event[\duration]) and: {event[\duration] > 0}, "positive event duration");
        check.((event[\beat] + event[\duration]) <= 640.000001, "event hold within form");
        check.(finite.(event[\amp]) and: {event[\amp].inclusivelyBetween(0, 2)},
            "bounded event amplitude");
        check.(finite.(event[\pan] ? 0) and: {(event[\pan] ? 0).inclusivelyBetween(-1, 1)},
            "bounded event pan");
        if(event[\pitch].notNil) {
            check.(finite.(event[\pitch]) and: {event[\pitch].inclusivelyBetween(0, 127)}, "MIDI pitch");
        };
        if(index > 0) {check.(event[\beat] >= events[index - 1][\beat], "chronological events")};
        if([\vocal, \chop, \motif].includes(event[\kind])) {
            sampleIndex = event[\sample];
            check.((sampleIndex.isNumber and: {sampleIndex == sampleIndex.asInteger}) and: {sampleIndex.inclusivelyBetween(0, 5)}, "sample index in range");
            if((sampleIndex.isNumber and: {sampleIndex == sampleIndex.asInteger}) and: {sampleIndex.inclusivelyBetween(0, 5)}) {
                check.(finite.(event[\position]) and: {event[\position] >= 0}, "sample cut starts in source");
                check.(finite.(event[\rate] ? 1) and: {(event[\rate] ? 1) > 0}, "positive sample rate");
                check.((event[\position] + (event[\duration] * seconds * (event[\rate] ? 1)))
                    <= (durations[sampleIndex] + 0.002), "sample cut ends in source");
            };
        };
    };
    bass = events.select { |event| event[\kind] == \bass };
    check.(bass.notEmpty, "bass populated");
    check.(bass.collect { |event| event[\beat] }.asSet.size == bass.size,
        "each shared bass onset has one pitch");
    check.(events.count { |event| event[\kind] == \vocal } == 4,
        "four complete vocal statements");
    [8.5, 240.5, 328.5].do { |start|
        ~swiLampCell.do { |note|
            check.(events.any { |event| event[\kind] == \lead and: {
                (event[\beat] - (start + note[0])).abs < 0.000001 and: {
                    event[\pitch] == note[1]
                }
            }}, "lamp identity across arrival encounter and return");
        };
    };
    ~swiLampCell.do { |note|
        check.(bass.any { |event| (event[\beat] - (320 + note[0])).abs < 0.000001 and: {
            event[\pitch] == (note[1] - 36)
        }}, "lamp answer becomes return bass");
    };
    [[60 * 4, 62 * 4], [64 * 4, 68 * 4]].do { |gap|
        check.(events.any { |event|
            [\kick, \snare, \hat, \ghost].includes(event[\kind]) and: {
                event[\beat] >= gap[0] and: {event[\beat] < gap[1]}
            }
        }.not, "central transition has no mandatory drum hits " ++ gap);
        check.(bass.any { |event|
            event[\beat] < gap[1] and: {(event[\beat] + event[\duration]) > gap[0]}
        }.not, "bass breathes through central transition " ++ gap);
    };
    full = ~swiMakeScore.(0, 160, 64, 9000);
    expectedEnd = 0.12 + (640 * seconds) + 12;
    check.((full.endTime - expectedEnd).abs < 0.000001, "full score includes 12-second tail");
    full.score.do { |row, index|
        check.(finite.(row[0]) and: {row[0] >= 0 and: {row[0] <= expectedEnd}}, "bounded OSC time");
        if(index > 0) {check.(row[0] >= full.score[index - 1][0], "OSC rows sorted")};
        if(row[1][0] == \s_new and: {row[1].includes(\hold)}) {
            check.(finite.(control.(row[1], \hold)) and: {control.(row[1], \hold) > 0}, "positive synth hold");
        };
    };
    check.(full.score.count { |row| row[1][0] == \b_allocRead } == 6, "full score allocates six buffers");
    check.(full.score.count { |row| row[1][0] == \b_free } == 6, "full score frees six buffers");
    processors = [\swfBass, \swrDrumSpace, \swiPadBus, \swiToneSpace, \swiVocalSpace, \swtDub, \swiMaster];
    rows = processors.collect { |name| full.score.detect { |row| row[1][0] == \s_new and: {row[1][1] == name} } };
    check.(rows.every(_.notNil), "all seven persistent processors present");
    if(rows.every(_.notNil)) {
        rows.do { |row, index|
            check.((row[0] - (0.04 + (index * 0.002))).abs < 0.000001, "ordered processor startup " ++ processors[index]);
            check.(row[1][3] == 1 and: {row[1][4] == 9000}, "processor appends to selected group");
        };
        check.(control.(rows[0][1], \out) == 64 and: {control.(rows[0][1], \amp) == 0}, "bass starts silent");
        check.(control.(rows[1][1], \in) == 68, "drum bus routing");
        check.(control.(rows[2][1], \in) == 76, "pad bus routing");
        check.(control.(rows[3][1], \in) == 66, "tone send routing");
        check.(control.(rows[4][1], \in) == 72, "vocal bus routing");
        check.(control.(rows[5][1], \in) == 74, "dub send routing");
        check.(control.(rows[6][1], \in) == 64 and: {control.(rows[6][1], \out) == 0}, "master output routing");
        bassNode = rows[0][1][2];
        stops = full.score.select { |row| row[1][0] == \n_set and: {
            row[1][1] == bassNode and: {control.(row[1], \amp) == 0}
        }};
        check.(stops.any { |row| (row[0] - (expectedEnd - 12)).abs < 0.000001 }, "bass stops before release tail");
        bass.do { |event|
            var end = event[\beat] + event[\duration];
            var superseded = bass.any { |next| next[\beat] > event[\beat] and: {next[\beat] <= end} };
            if(superseded) {
                check.(stops.any { |row| (row[0] - (0.12 + (end * seconds))).abs < 0.000001 }.not,
                    "superseded bass note does not mute successor at beat " ++ end);
            };
        };
    };
    custom = ~swiMakeScore.(0, 160, 64, 9000, false, nil, customBuffers);
    check.(custom.score.any { |row| [\b_allocRead, \b_free, \g_new].includes(row[1][0]) }.not,
        "live score uses caller-owned buffers and group");
    sources = events.select { |event| [\vocal, \chop, \motif, \piano].includes(event[\kind]) };
    sources.do { |event|
        var synth = if(event[\kind] == \vocal) {\swrVocal} {
            if(event[\kind] == \piano) {\swrPiano} {\swtSlice}
        };
        var time = 0.12 + (event[\beat] * seconds);
        var index = if(event[\kind] == \piano) {4} {event[\sample]};
        match = custom.score.any { |row|
            (row[0] - time).abs < 0.000001 and: {row[1][0] == \s_new and: {
                row[1][1] == synth and: {control.(row[1], \buf) == customBuffers[index]}
            }}
        };
        check.(match, "sample event uses caller buffer at beat " ++ event[\beat]);
    };
    [\bass, \vocal].do { |kind|
        cross = events.detect { |event|
            var nextBar = (event[\beat] / 4).floor + 1;
            event[\kind] == kind and: {(nextBar * 4) < (event[\beat] + event[\duration])}
        };
        check.(cross.notNil, "sustained " ++ kind ++ " crosses bar boundary");
        if(cross.notNil) {
            begin = (cross[\beat] / 4).floor + 1;
            passage = ~swiMakeScore.(begin, 1, 64, 9000, false, nil, customBuffers);
            check.((passage.endTime - (0.12 + (4 * seconds) + 12)).abs < 0.000001, "one-bar passage duration");
            if(kind == \bass) {
                match = passage.score.any { |row| (row[0] - 0.12).abs < 0.000001 and: {
                    row[1][0] == \n_set and: {control.(row[1], \freq).notNil and: {
                        (control.(row[1], \freq) - cross[\pitch].midicps).abs < 0.000001
                    }}
                }};
            } {
                finish = cross[\position] + (((begin * 4) - cross[\beat]) * seconds * (cross[\rate] ? 1));
                match = passage.score.any { |row| (row[0] - 0.12).abs < 0.000001 and: {
                    row[1][0] == \s_new and: {row[1][1] == \swrVocal and: {
                        (control.(row[1], \position) - finish).abs < 0.000001 and: {
                            control.(row[1], \buf) == customBuffers[cross[\sample]]
                        }
                    }}
                }};
            };
            check.(match, "passage reconstructs held " ++ kind ++ " at source position");
        };
    };
    // Deliberately straddle a bar with two held bass notes to exercise the
    // latest-note rule independently of this arrangement's onset placement.
    ~swiAllEvents = [
        (kind: \bass, beat: 0, duration: 6, pitch: 38, amp: 0.1),
        (kind: \bass, beat: 2, duration: 6, pitch: 41, amp: 0.1)
    ];
    {
        passage = ~swiMakeScore.(1, 1, 64, 9000, false, nil, customBuffers);
        rows = passage.score.select { |row| (row[0] - 0.12).abs < 0.000001 and: {
            row[1][0] == \n_set and: {control.(row[1], \freq).notNil}
        }};
        check.(rows.size == 1, "synthetic overlapping bass passage restores exactly one note");
        if(rows.size == 1) {
            check.((control.(rows[0][1], \freq) - 41.midicps).abs < 0.000001,
                "synthetic overlapping bass passage restores latest pitch");
        };
    }.protect {~swiAllEvents = events};
    [[-1,1], [160,1], [0,0], [0.5,1], [0,1.5], [154,7], [0,-1]].do { |range|
        rejection = false;
        try {~swiMakeScore.(range[0], range[1])} {rejection = true};
        check.(rejection, "invalid passage rejected " ++ range);
    };
    rejection = false;
    try {~swiMakeScore.(0, 1, 16, 1000, false, nil, [0, 1])} {rejection = true};
    check.(rejection, "invalid buffer count rejected");
} { |error| failures = failures + 1; error.reportError };
if(failures == 0) {["SWI_CHECKS_PASSED", assertions].postln} {
    ["SWI_CHECKS_FAILED", failures, assertions].postln
};
failures.min(1).exit;
)
