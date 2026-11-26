// Ten-bar listening pass: eight bars of rhythmic development, then the landing.
// SWK_MODE=control or candidate. SWK_SCORE_OSC exports through the existing song builder.
(
var directory = thisProcess.nowExecutingPath.dirname;
var mode = "SWK_MODE".getenv ? "candidate", output = "SWK_SCORE_OSC".getenv;
var priorSetup = ~swiSetupOnly, original, kit, events, append, decorate, merge, score;
var first = 80, bars = 10, begin = 320, alteredEnd = 352;
var assert = { |condition, message| if(condition.not) {Error(message).throw} };
var controlNotes, candidateNotes, frozenMusic, actualMusic;

~swiSetupOnly = true;
{ (directory.dirname +/+ "lamp-return/score.scd").load }.protect {~swiSetupOnly = priorSetup};
original = ~swiAllEvents;
kit = [\kick, \snare, \hat, \ghost];
events = List.new;
assert.(mode == "control" or: {mode == "candidate"}, "Choose control or candidate");

append = { |beat, kind, amp, duration, pan = 0, wet = 0.08|
    events.add((kind: kind, beat: begin + beat, amp: amp, duration: duration,
        pan: pan, wet: wet, rate: 1));
};
// Keep the existing kick and principal backbeat below the changing subdivisions.
events.addAll(original.select { |event|
    event[\beat] >= begin and: {event[\beat] < (begin + 28) and: {
        event[\kind] == \kick or: {
            event[\kind] == \snare and: {event[\amp] >= 0.17}
        }
    }}
});
// Tisra, khanda, and misra subdivisions, voiced as alternating kit strokes.
// Group accents are 3, 3+2, and 3+2+2. Some weak slots rest to let accents speak.
decorate = { |firstBeat, beats, subdivision, accents, strength = 1|
    beats.do { |beat|
        subdivision.do { |slot|
            var accent = accents.includes(slot), at = firstBeat + beat + (slot / subdivision);
            var kind = if(accent, \hat, if(slot.even, \ghost, \snare));
            var amp = if(accent, 0.13, if(kind == \snare, 0.065, 0.16));
            var rest = (subdivision == 7) and: {slot == 4 and: {beat.even}};
            if(rest.not) {
                append.(at, kind, amp * strength * [1, 0.87, 0.95, 0.83].wrapAt(beat),
                    if(kind == \hat, 0.12, 0.16),
                    if(slot.even, -0.16, 0.16), if(accent, 0.11, 0.055));
            };
        };
    };
};
decorate.(0, 8, 3, [0], 0.92);
decorate.(8, 8, 5, [0, 3], 1);
decorate.(16, 8, 7, [0, 3, 5], 1.03);
decorate.(24, 4, 5, [0, 3], 1);

// Mora-inspired closing arithmetic: (6 strokes + 1 rest) twice, then 6 strokes.
// Twenty khanda subdivisions fill four beats and resolve at the next downbeat.
append.(28, \kick, 0.37, 0.60);
3.do { |repeat|
    6.do { |stroke|
        var kind = [\snare, \ghost, \hat, \snare, \ghost, \hat][stroke];
        var amp = [0.14, 0.18, 0.10, 0.105, 0.16, 0.085][stroke];
        append.(28 + ((repeat * 7 + stroke) / 5), kind,
            amp * (1 + (repeat * 0.07)), 0.13,
            [-0.13, 0.13].wrapAt(stroke), 0.075);
    };
};
// The landing and following two bars are the original arrangement.
merge = Dictionary.new;
events.do { |event|
    var key = event[\kind].asString ++ ":" ++ event[\beat].round(0.000001).asString;
    var current = merge[key];
    if(current.isNil) {merge[key] = event} {
        current[\amp] = current[\amp].max(event[\amp]);
        current[\wet] = current[\wet].max(event[\wet]);
    };
};
~swkDrums = merge.values.asArray.sort { |a,b| a[\beat] < b[\beat] };
~swkDrums.do { |event|
    assert.(event[\beat] >= begin and: {event[\beat] < alteredEnd}, "Drum outside audition window");
    assert.(event[\duration] > 0 and: {event[\amp] < 0.5}, "Invalid drum event");
};
assert.((28 + ((2 * 7 + 6) / 5)) == 32, "Closing cadence must land at beat 32");
~swiAllEvents = if(mode == "candidate") {
    (original.reject { |event| kit.includes(event[\kind]) and: {
        event[\beat] >= begin and: {event[\beat] < alteredEnd}
    }} ++ ~swkDrums).sort { |a,b| a[\beat] < b[\beat] }
} {original};
frozenMusic = original.reject { |event| kit.includes(event[\kind]) };
actualMusic = ~swiAllEvents.reject { |event| kit.includes(event[\kind]) };
assert.(frozenMusic.size == actualMusic.size and: {
    frozenMusic.every { |event| actualMusic.any { |other| event === other } }
}, "Music events changed");
controlNotes = original.count { |event| kit.includes(event[\kind]) and: {
    event[\beat] >= begin and: {event[\beat] < alteredEnd}
}};
candidateNotes = ~swkDrums.size;
score = ~swiMakeScore.(first, bars);
assert.(output.notNil, "Set SWK_SCORE_OSC for the short listening render");
score.write(output, TempoClock.new(1));
["SWK_EXPORTED", mode, score.endTime, controlNotes, candidateNotes].postln;
0.exit;
)
