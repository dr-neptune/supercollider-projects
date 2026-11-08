// Pure score decisions shared by playback and language-only checks.
// Bars are one-based; event rows are [sixteenth in bar, MIDI pitch, hold in sixteenths, velocity].
(
~swhFormLead = [[0,12,1.7], [3,19,1.0], [6,14,2.4], [10,24,1.6],
        [14,-1,1.6], [17,26,1.0], [20,14,2.2], [24,19,1.8], [29,14,1.0]];
~swhFormResponse = [[2,26,1.5], [8,19,1.4], [12,24,1.5],
        [16,31,1.1], [22,26,1.5], [27,-1,1.5]];
~swhFormWalkingLeads = [
        // Dm9: a low A-E-D question, answered one register higher on A.
        [[0,7,8.0,91,0], [5,14,3.5,78,0], [8,12,7.0,85,0], [15,15,2.0,75,0],
            [18,19,5.5,85,0], [23,14,3.0,79,0], [27,12,6.5,87,0]],
        // Bbmaj7(#11): A-E-D becomes major seventh, sharp eleven, and third.
        [[0,7,7.5,88,0], [6,23,5.5,82,0], [11,18,4.5,80,0], [16,16,8.0,89,0],
            [24,7,0.8,76,0], [25,7,0.8,82,12], [26,7,0.8,86,24],
            [27,7,0.8,78,0], [28,7,0.8,83,12], [29,7,4.5,87,24]],
        // Gm9: ninth and third lead into the high D, shared with the next chord.
        [[0,0,7.5,90,0], [6,7,5.5,81,0], [11,14,6.0,83,0], [16,15,5.0,87,0],
            [22,7,0.8,78,0], [23,7,0.8,83,12], [24,7,0.8,88,24],
            [25,7,0.8,79,0], [26,7,0.8,85,12], [27,7,6.0,90,24]],
        // Dm(add9): descend through C-A-E-D and leave the cadence ringing.
        [[0,19,7.0,85,0], [7,22,4.0,80,0], [12,19,6.0,84,0],
            [19,14,6.0,78,0], [26,12,7.5,91,0]]
    ];
~swhFormWalkingResponse = [
        [1,31,5.5,77], [6,26,2.5,70], [11,24,5.5,76], [16,19,4.0,72],
        [21,-1,3.0,75], [26,26,3.5,71], [31,24,5.5,77], [36,31,4.0,75],
        [41,26,2.5,70], [46,24,5.5,77], [51,19,4.0,72], [56,-1,3.0,75],
        [61,26,3.5,71], [66,31,5.5,78], [71,26,2.5,71], [76,24,5.5,76],
        [81,19,4.0,72], [86,-1,3.0,75], [91,26,3.5,71], [96,24,6.0,79],
        [101,19,4.0,72], [106,26,2.5,71], [111,27,4.0,76], [116,31,4.0,78],
        [121,26,3.5,72], [126,24,6.0,79]
    ];
~swhFormLinkedBass = [
        [0,0,2.5,107], [5.5,0,1.0,85], [10,7,2.25,96],
        [16,0,2.5,107], [22,12,1.5,88], [25.5,7,1.0,94], [30,0,1.0,82]
    ];
~swhFormMainHarmony = [
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [53,57,60,64]), // Dm9
        (root: 34, bass: 22, third: 4, fourth: 6, chord: [53,57,62,64]), // Bbmaj7(#11)
        (root: 43, bass: 31, third: 3, fourth: 5, chord: [53,58,62,69]), // Gm9
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [50,57,62,64])  // Dm(add9)
    ];
~swhFormLampHarmony = [
        (root: 41, bass: 29, third: 4, fourth: 5, chord: [57,60,64,67]), // Fmaj9
        (root: 36, bass: 28, third: 4, fourth: 5, chord: [55,60,62,64]), // Cadd9/E
        (root: 34, bass: 22, third: 4, fourth: 6, chord: [53,57,62,64]), // Bbmaj7(#11)
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [53,57,60,64])  // Dm9
    ];
~swhFormVocalIntroHarmony = [
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [50,57,60,64]),
        (root: 34, bass: 22, third: 4, fourth: 6, chord: [46,53,57,60]),
        (root: 43, bass: 31, third: 3, fourth: 5, chord: [43,50,53,57]),
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [50,57,62,64])
    ];
~swhFormVocalIntroLamp = [[0,69,74], [12,76,77], [24,74,74]];
~swhFormLamp = [[0,69], [12,76], [24,74]];

~swhFormCueStarts = (lamp_answer: 118, swell_return: 380, door_echo: 462);
~swhFormSections = [
    (role: \leaving, name: "Leaving", start: 1, bars: 12, style: \vocalIntro, guitar: 0.10, counter: 0.035, bass: 0.13, piano: 0, bed: 0.085, lamp: 0.13, wash: 0.52),
    (role: \presentation, name: "The familiar route", start: 13, bars: 8, style: \walk, guitar: 0.15, counter: 0.065, bass: 0.16, piano: 0.025, bed: 0.035, lamp: 0, wash: 0.40),
    (role: \reply, name: "Across the street", start: 21, bars: 8, style: \walk, guitar: 0.15, counter: 0.065, bass: 0.16, piano: 0.020, bed: 0.035, lamp: 0, wash: 0.40),
    (role: \lamp, name: "The lamp comes on", start: 29, bars: 8, style: \notice, guitar: 0.10, counter: 0.035, bass: 0.13, piano: 0, bed: 0.085, lamp: 0.13, wash: 0.52),
    (role: \hookReturn, name: "Continuing home", start: 37, bars: 8, style: \walk, guitar: 0.15, counter: 0.080, bass: 0.16, piano: 0.03, bed: 0.12, lamp: 0.10, wash: 0.57),
    (role: \withdrawal, name: "A quieter turning", start: 45, bars: 8, style: \walk, guitar: 0.12, counter: 0, bass: 0.15, piano: 0, bed: 0.10, lamp: 0.07, wash: 0.50),
    (role: \breakdown, name: "The space between", start: 53, bars: 8, style: \notice, guitar: 0.055, counter: 0, bass: 0.14, piano: 0, bed: 0.09, lamp: 0.085, wash: 0.33),
    (role: \middle, name: "Another way home", start: 61, bars: 16, style: \notice, guitar: 0.13, counter: 0.055, bass: 0.14, piano: 0, bed: 0.115, lamp: 0.065, wash: 0.42),
    (role: \build, name: "The path returns", start: 77, bars: 8, style: \walk, guitar: 0.14, counter: 0.075, bass: 0.16, piano: 0.02, bed: 0.18, lamp: 0.07, wash: 0.50),
    (role: \finalHook, name: "The familiar light", start: 85, bars: 8, style: \walk, guitar: 0.15, counter: 0.080, bass: 0.17, piano: 0.03, bed: 0.30, lamp: 0.10, wash: 0.60),
    (role: \preparation, name: "The light upstairs", start: 93, bars: 4, style: \bloom, guitar: 0.10, counter: 0, bass: 0.17, piano: 0, bed: 0.58, lamp: 0.10, wash: 0.68),
    (role: \culmination, name: "Take your time", start: 97, bars: 4, style: \bloom, guitar: 0.08, counter: 0, bass: 0.17, piano: 0, bed: 0.65, lamp: 0.08, wash: 0.72),
    (role: \aftermath, name: "The answer settles", start: 101, bars: 8, style: \bloom, guitar: 0.09, counter: 0, bass: 0.14, piano: 0, bed: 0.42, lamp: 0.075, wash: 0.60),
    (role: \arrival, name: "At the door", start: 109, bars: 12, style: \arrival, guitar: 0.08, counter: 0, bass: 0.11, piano: 0, bed: 0.075, lamp: 0.10, wash: 0.52)
];

~swhFormBar = { |number|
    var section = ~swhFormSections.detect { |item| (number >= item.start) and: { number < (item.start + item.bars) } };
    if(section.isNil) { nil } {
        var bar = number - section.start, role = section.role;
        var harmony = switch(role,
            \leaving, { ~swhFormVocalIntroHarmony.wrapAt(bar.div(2)) },
            \lamp, { ~swhFormLampHarmony.wrapAt(bar.div(2)) },
            \middle, { ~swhFormLampHarmony.wrapAt(bar.div(2)) },
            \culmination, { ~swhFormMainHarmony.wrapAt(2 + bar.div(2)) },
            \aftermath, { ~swhFormMainHarmony.wrapAt(2 + bar.div(2)) },
            \arrival, { ~swhFormMainHarmony.last },
            { ~swhFormMainHarmony.wrapAt(bar.div(2)) });
        var result = (section: section, role: role, bar: bar, harmony: harmony, style: section.style,
            walking: section.style == \walk, leadGain: section.guitar, counterGain: section.counter,
            pianoGain: section.piano, bassGain: section.bass, padGain: section.bed,
            lampGain: section.lamp, drumGain: 1, wash: section.wash, singerSpace: 1,
            leadSpace: if([\leaving,\lamp,\arrival].includes(role), -3.dbamp, 1));
        switch(role,
            \leaving, { result.counterGain = section.counter * if(bar < 4, 0, if(bar < 8, 0.5, 0.75)) },
            \presentation, { result.counterGain = section.counter * 0.45 },
            \reply, {
                result.leadGain = section.guitar * if(bar.even, 1, 0.45);
                result.counterGain = section.counter * if(bar.even, 0.35, 1);
            },
            \middle, { result.counterGain = if(bar < 8, 0, section.counter); result.drumGain = if(bar < 8, 0.65, 0.82) },
            \build, {
                result.counterGain = section.counter * (bar / 7);
                result.padGain = section.bed * bar.linlin(0,7,0.65,1.5);
                result.drumGain = bar.linlin(0,7,0.6,1);
            },
            \preparation, { result.padGain = section.bed * bar.linlin(0,3,0.8,1) },
            \culmination, { result.singerSpace = -1.5.dbamp; result.leadSpace = -1.5.dbamp },
            \aftermath, {
                result.padGain = section.bed * bar.linlin(0,7,1,0.22);
                result.leadGain = section.guitar * bar.linlin(0,7,1,0.4);
                result.drumGain = bar.linlin(0,7,0.9,0.4);
            },
            \arrival, {
                result.padGain = section.bed * [1,0.96,0.88,0.8,0.7,0.6,0.48,0.35,0.22,0.10,0,0][bar];
                result.bassGain = section.bass * bar.linlin(0,11,1,0.2);
                result.lampGain = section.lamp * bar.linlin(0,11,1,0.3);
                result.drumGain = if(bar < 2, 0.45, 0);
            }
        );
        result
    }
};

~swhFormEvents = { |number|
    var config = ~swhFormBar.(number), events = (lead: [], counter: [], piano: [], lamp: [], pad: []);
    if(config.notNil) {
        var bar = config.bar, role = config.role, harmony = config.harmony;
        var root = harmony.root, pairStart = bar % 2 * 16;
        var rows = if(config.walking, ~swhFormWalkingLeads.wrapAt(bar.div(2)), ~swhFormLead);
        var counters = if(config.walking, ~swhFormWalkingResponse, ~swhFormResponse);
        events.lead = rows.select { |row| (row[0] >= pairStart) and: { row[0] < (pairStart + 16) } }.collect { |row|
            var pitch = root + if(row[1] == -1, harmony.third + 12, row[1]);
            if(config.walking) {
                pitch = pitch + if([\reply,\hookReturn,\withdrawal,\build].includes(role), row[4].min(12), row[4]);
            };
            [row[0] - pairStart, pitch, row[2], if(config.walking, row[3], if([0,14].includes(row[0]),99,84))]
        };
        if(config.pianoGain > 0) {
            events.piano = rows.select { |row| (row[0] >= pairStart) and: { row[0] < (pairStart + 16) } }.collect { |row|
                [row[0] - pairStart, root + if(row[1] == -1, harmony.third + 12, row[1]) + 12, 0.30/(60/116/4), 74]
            };
        };
        events.counter = counters.select { |row|
            var start = if(config.walking, bar % 8 * 16, pairStart);
            (row[0] >= start) and: { row[0] < (start + 16) }
        }.collect { |row|
            [row[0] % 16, root + if(row[1] == -1, harmony.fourth + 24, row[1]), row[2], if(config.walking,row[3],78)]
        };
        if(config.counterGain == 0) { events.counter = [] };
        if([\reply,\hookReturn,\withdrawal,\build].includes(role)) {
            events.lead = events.lead.collect { |event| var copy = event.copy; if(copy[1] > 65) { copy[1] = copy[1] - 12 }; copy };
        };
        switch(role,
            \lamp, {
                events.counter = [];
                events.lead = case
                    { bar < 2 } { if(bar.even, [[0,53,8,78]], [[8,60,5,73]]) }
                    { bar < 6 } { [] }
                    { bar == 6 } { [[0,57,5,80],[9,64,5,75]] }
                    { true } { [[2,62,10,80]] };
            },
            \withdrawal, {
                events.lead = if(bar < 4, events.lead.select { |e| e[0] < 9 },
                    if(bar.even, [[0,if(bar < 6,55,50),10,78]], []));
            },
            \breakdown, { events.lead = if([0,4].includes(bar), [[0,50,12,70]], []) },
            \middle, {
                // Two related F-E-D answers. Phrase two leaves gaps for lower counter replies.
                events.lead = [
                    [[0,65,8,83],[11,64,5,76]], [[6,62,10,81]],
                    [[0,65,9,82],[12,67,4,74]], [[5,64,7,78],[13,62,5,81]],
                    [[0,65,8,81],[10,64,6,75]], [[7,62,9,79]],
                    [[0,69,7,82],[10,64,5,76]], [[5,62,11,84]]
                ].wrapAt(bar).collect(_.copy);
                if(bar >= 8) {
                    events.lead = events.lead.collect { |e| var copy = e.copy; copy[2] = copy[2] * 0.8; copy };
                    events.counter = if(bar.even, [[8,57,4,73]], [[0,53,5,75],[11,57,4,72]]);
                };
            },
            \build, {
                events.lead = events.lead.select { |e| (bar >= 4) or: { e[0] < 10 } };
                if(bar < 4) { events.counter = events.counter.select { |e| e[0] >= 8 } };
                if(bar == 7) { events.lead = events.lead.select { |e| e[0] < 8 }; events.counter = [] };
            },
            \preparation, { events.lead = if(bar.even, [[0,root+12,10,80]], []); events.counter = [] },
            \culmination, { events.lead = if(bar.even, [[0,root+12,9,76]], []); events.counter = [] },
            \aftermath, { events.lead = if(bar < 4, if(bar.even, [[0,root+12,10,76]], []), if(bar == 6,[[0,50,12,70]],[])) },
            \arrival, { events.lead = switch(bar, 0, { [[0,62,20,75]] }, 1, { [[8,57,4,70],[12,62,8,74]] }, { [] }); events.counter = [] }
        );
        if(role == \build) {
            events.piano = events.piano.select { |e| events.lead.any { |lead| lead[0] == e[0] } };
        };
        // Keep the approved twelve-bar lamp figure and its exact timing/voicing.
        if(role == \leaving) {
            events.lamp = ~swhFormVocalIntroLamp.select { |row| row[0].div(16) == (bar % 4) }.collect { |row|
                [row[0]%16, if(root == 43,row[2],row[1]), 1.1/(60/116/4),72]
            };
        } {
            var period = if(role == \hookReturn,8,4);
            if(config.lampGain > 0) {
                events.lamp = ~swhFormLamp.select { |row| row[0].div(16) == (bar % period) }.collect { |row|
                    [row[0]%16,row[1],1.1/(60/116/4),72]
                };
            };
            if(role == \breakdown) { events.lamp = if([1,5].includes(bar), [[4,69,8,64]], []) };
            if(role == \middle) { events.lamp = if((bar%4)==3, [[12,69,7,64]], []) };
            if([\preparation,\culmination,\aftermath].includes(role)) { events.lamp = if(bar.even, [[12,69,8,64]], []) };
            if(role == \arrival) {
                events.lamp = switch(bar, 2, { [[0,69,8,62]] }, 6, { [[0,74,8,60]] }, 9, { [[2,76,1.4/(60/116/4),56]] }, { [] });
            };
        };
        if(bar.even and: { config.padGain > 0 }) { events.pad = harmony.chord.collect { |pitch| [0,pitch,30,78] } };
    };
    events
};

// Every non-intro kick is made here together with its bass note. Existing kit
// fills survive in full-pulse sections; sparse sections use the same instruments.
~swhFormRhythm = { |number, sourceDrums|
    var config = ~swhFormBar.(number), bass = [], drums = [];
    if(config.notNil) {
        var bar = config.bar, role = config.role, paired;
        if(config.walking) {
            paired = ~swhFormLinkedBass.select { |hit| hit[0].div(16) == (bar%2) }.collect { |hit|
                [hit[0]%16, config.harmony.bass+hit[1], hit[3]]
            };
            if(role == \build) {
                paired = paired.keep([1,1,2,2,3,3,4,4][bar]);
                if(bar == 7) { paired = paired.select { |e| e[0] < 8 } };
            };
            drums = sourceDrums.reject { |hit| hit[1] == \kick };
            if(role == \build) {
                drums = drums.select { |e| if(bar < 4, [\snare,\hat].includes(e[1]) and: { [4,8,12].includes(e[0].round(1).asInteger) }, true) };
                if(bar == 7) { drums = drums.select { |e| e[0] < 8 } };
            };
        } {
            if(role == \leaving) {
                // Intro's existing grid is supplied as drums to preserve every hit.
                drums = sourceDrums.reject { |hit| hit[1] == \kick };
                paired = sourceDrums.select { |hit| hit[1] == \kick }.collect { |hit| [hit[0],config.harmony.bass,if(hit[2]>=0.5,104,83)] };
            } {
                if([\breakdown,\middle,\arrival,\aftermath].includes(role)) {
                    paired = if(bar.even and: { (role != \arrival) or: { bar == 0 } }, [[0,config.harmony.bass,96]], []);
                    drums = if(role == \arrival, [],
                        [[8,\snare,if(role==\breakdown,0.16,0.22),0.30,1,-0.08,0,0.20]]);
                    if(role == \middle and: { bar >= 8 }) { drums = drums.add([12,\hat,0.07,0.045,1,0.28,0,0.10]) };
                } {
                    drums = sourceDrums.reject { |hit| hit[1] == \kick };
                    paired = sourceDrums.select { |hit| hit[1] == \kick }.collect { |hit| [hit[0],config.harmony.bass,if(hit[2]>=0.5,104,83)] };
                };
            };
        };
        bass = paired;
        paired.do { |hit| drums = drums.add([hit[0],\kick,if(hit[0]==0,0.55,0.43),0.33,1,0,0,0.10]) };
        drums = drums.sort { |a,b| a[0] < b[0] };
    };
    (bass: bass, drums: drums)
};
)
