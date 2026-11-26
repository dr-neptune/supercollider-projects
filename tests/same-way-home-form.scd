// Language-only behavioral checks. No server, samples or plugins are booted.
(
var root = thisProcess.nowExecutingPath.dirname.dirname;
var checks = 0, failures = 0;
var check = { |condition, message|
    checks = checks + 1;
    if(condition.not) { failures = failures + 1; ("FAIL: " ++ message).postln };
};
var formFile = root +/+ "tracks/same-way-home/parts/form.scd";
if(File.exists(formFile)) { formFile.load };
check.(~swhFormBar.notNil and: { ~swhFormEvents.notNil },
    "the scheduler must expose 120-bar form decisions and real musical events");
if(failures == 0) {
    var sections = ~swhFormSections;
    check.(sections.sum { |section| section.bars } == 120, "music lasts 120 bars");
    [[1,\leaving],[13,\presentation],[21,\reply],[29,\lamp],[37,\hookReturn],
        [45,\withdrawal],[53,\breakdown],[61,\middle],[77,\build],[85,\finalHook],
        [93,\preparation],[97,\culmination],[101,\aftermath],[109,\arrival]].do { |pair|
        check.(~swhFormBar.(pair[0]).role == pair[1], "role at bar " ++ pair[0]);
    };
    check.(~swhFormBar.(120).role == \arrival, "last bar belongs to arrival");
    check.(~swhFormBar.(121).isNil, "no event decisions after bar 120");
    check.(~swhFormBar.(0).isNil, "no event decisions before bar 1");
    check.(~swhFormCueStarts[\lamp_answer] == 118, "lamp pickup stays at beat 118");
    check.(~swhFormCueStarts[\swell_return] == 380, "complete crest pickup moves to beat 380");
    check.(~swhFormCueStarts[\door_echo] == 462, "complete final pickup moves to beat 462");
    [1,4].do { |bar| check.(~swhFormBar.(bar).counterGain == 0, "intro counter silent at " ++ bar) };
    check.((~swhFormBar.(5).counterGain - 0.0175).abs < 0.00001, "intro counter half level");
    check.((~swhFormBar.(9).counterGain - 0.02625).abs < 0.00001, "intro counter three-quarter level");
    check.((~swhFormBar.(13).counterGain - 0.02925).abs < 0.00001, "presentation counter 45 percent");
    check.(~swhFormEvents.(13).lead.collect { |event| event[1] } == [45,52,50,53],
        "first hook bar retains its A-E-D-F pitches");
    check.(~swhFormEvents.(16).piano.notNil, "scheduler exposes piano pitches separately from lead octave flourish");
    if(~swhFormEvents.(16).piano.notNil) {
        check.(~swhFormEvents.(16).piano.collect { |event| event[1] } == [62,53,53,53,53,53,53],
            "piano follows original unshifted hook through the high lead flourish");
    };
    check.(~swhFormEvents.(16).lead.collect { |event| event[1] }.includes(65), "first high F flourish retained");
    check.(~swhFormEvents.(24).lead.every { |e| e[1] < 65 }, "reply lowers repeated high F flourish");
    check.(~swhFormEvents.(40).lead.every { |e| e[1] < 65 }, "hook return withholds repeated high F flourish");
    check.(~swhFormBar.(21).leadGain > ~swhFormBar.(22).leadGain, "reply alternates lead dominance");
    check.(~swhFormBar.(21).counterGain < ~swhFormBar.(22).counterGain, "reply alternates counter dominance");
    (31..34).do { |bar| check.(~swhFormEvents.(bar).lead.isEmpty, "whole lamp vocal has no lead attack at " ++ bar) };
    (45..60).do { |bar| check.(~swhFormEvents.(bar).counter.isEmpty, "withdrawal/breakdown omit counter at " ++ bar) };
    check.(~swhFormEvents.(61).lead.collect { |e| e[1] } == [65,64], "middle opens F-E answer");
    check.(~swhFormEvents.(62).lead.collect { |e| e[1] }.includes(62), "middle resolves answer to D");
    check.((61..68).sum { |bar| ~swhFormEvents.(bar).counter.size } == 0, "first middle phrase leaves room");
    check.((69..76).sum { |bar| ~swhFormEvents.(bar).counter.size } > 0, "second middle phrase adds replies");
    check.(~swhFormRhythm.(77, [[4.025,\snare,0.48,0.39,1,-0.08,0,0.38]]).drums.any { |e| e[1] == \snare },
        "early build keeps the accepted slightly delayed backbeat");
    check.(~swhFormEvents.(84).lead.every { |e| e[0] < 8 }, "build breath clears final half bar");
    (93..100).do { |bar|
        check.(~swhFormEvents.(bar).lead.every { |e| e[1] < 69 }, "crest reserves high register at " ++ bar);
        check.(~swhFormEvents.(bar).counter.isEmpty, "crest does not compete with singer at " ++ bar);
    };
    check.(~swhFormBar.(97).singerSpace == -1.5.dbamp, "pad duck follows relocated crest");
    check.(~swhFormBar.(57).singerSpace == 1, "old crest coordinates no longer duck pad");
    check.(~swhFormBar.(101).padGain > ~swhFormBar.(108).padGain, "aftermath progressively tapers pad");
    check.(~swhFormBar.(109).padGain > ~swhFormBar.(116).padGain, "arrival progressively tapers pad");
    check.(~swhFormEvents.(109).lead.first[1] == 62, "arrival starts on D");
    (111..120).do { |bar| check.(~swhFormEvents.(bar).lead.isEmpty, "arrival fragment ends after bar 110"); };
    check.(~swhFormEvents.(118).lamp.any { |e| e[1] == 76 }, "final E survives over D foundation");
    [119,120].do { |bar|
        check.(~swhFormEvents.(bar).values.every(_.isEmpty), "last two bars reserved for release");
    };
    (1..120).do { |bar|
        var config = ~swhFormBar.(bar), events = ~swhFormEvents.(bar);
        var drums = ~swhFormRhythm.(bar, [[0,\kick,0.5,0.3,1,0,0,0.1], [8,\snare,0.2,0.2,1,0,0,0.1]]);
        events.values.do { |list| list.do { |event|
            check.([0,2,4,5,7,9,10].includes(event[1] % 12), "D natural minor at " ++ bar ++ ": " ++ event);
            check.(event[0] >= 0 and: { event[0] < 16 }, "event inside bar " ++ bar);
        } };
        drums.bass.do { |event|
            check.([0,2,4,5,7,9,10].includes(event[1] % 12), "D-natural-minor bass at " ++ bar);
        };
        check.(drums.bass.collect { |hit| hit[0] } == drums.drums.select { |hit| hit[1] == \kick }.collect { |hit| hit[0] },
            "bass follows every kick at bar " ++ bar);
    };
    check.(~swhFormRhythm.(13, []).bass.collect { |e| e[0] } == [0,5.5,10], "hook first bar exact rhythm");
    check.(~swhFormRhythm.(14, []).bass.collect { |e| e[0] } == [0,6,9.5,14], "hook second bar exact rhythm");
    check.(~swhFormRhythm.(13, []).bass.collect { |e| e[1] } == [26,26,33], "hook first bar exact bass pitches");
    check.(~swhFormRhythm.(14, []).bass.collect { |e| e[1] } == [26,38,33,26], "hook second bar exact bass pitches");
};
check.(thisProcess.interpreter.compile(File.readAllString(root +/+ "tracks/same-way-home/score-120-bars.scd")).notNil,
    "the 120-bar score compiles without executing playback");
("Form checks: " ++ checks ++ ", failures: " ++ failures).postln;
if(failures == 0, { 0.exit }, { 1.exit });
)
