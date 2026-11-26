// The existing footwork groove, with three brief phrase-ending flourishes.
// SWK_MODE=control or candidate; SWK_SCORE_OSC writes the short audition.
(
var directory = thisProcess.nowExecutingPath.dirname;
var mode = "SWK_MODE".getenv ? "candidate", output = "SWK_SCORE_OSC".getenv;
var priorSetup = ~swiSetupOnly, original, flourishes = List.new, candidate;
var windows = [[327, 328], [335, 336], [349.8, 352]];
var inFlourish, isDecoration, append, merge, score, controlNotes, candidateNotes;
var assert = { |condition, message| if(condition.not) {Error(message).throw} };

~swiSetupOnly = true;
{ (directory.dirname +/+ "lamp-return/score.scd").load }.protect {~swiSetupOnly = priorSetup};
original = ~swiAllEvents;
assert.(mode == "control" or: {mode == "candidate"}, "Choose control or candidate");
inFlourish = { |beat| windows.any { |window| beat >= window[0] and: {beat < window[1]} } };
isDecoration = { |event|
    [\hat, \ghost].includes(event[\kind]) or: {
        event[\kind] == \snare and: {event[\amp] < 0.17}
    }
};
append = { |beat, kind, amp, pan = 0|
    flourishes.add((kind: kind, beat: beat, duration: 0.15,
        amp: amp, pan: pan, rate: 1, wet: 0.08));
};
// A one-beat quintuplet flick: 3+2 accents at the end of the second bar.
5.do { |slot|
    append.(327 + (slot / 5), [\hat, \ghost, \snare, \hat, \ghost][slot],
        [0.115, 0.17, 0.09, 0.13, 0.15][slot],
        [-0.16, 0.12].wrapAt(slot));
};
// A one-beat septuplet answer: 3+2+2, then back onto the existing kick.
7.do { |slot|
    append.(335 + (slot / 7), [\hat, \ghost, \snare, \hat, \ghost, \hat, \snare][slot],
        [0.125, 0.16, 0.08, 0.115, 0.16, 0.13, 0.085][slot],
        [0.16, -0.12].wrapAt(slot));
};
// Short mora-inspired turn: 3 strokes, rest, 3 strokes, rest, 3 strokes.
// Eleven fifth-beat units begin 2.2 beats before the downbeat at beat 352.
3.do { |repeat|
    3.do { |stroke|
        append.(349.8 + (((repeat * 4) + stroke) / 5),
            [\hat, \ghost, \snare][stroke],
            [0.105, 0.17, 0.095][stroke] * (1 + (repeat * 0.07)),
            [-0.1, 0.1, 0].wrapAt(stroke));
    };
};
assert.((349.8 + (11 / 5) - 352).abs < 0.000001, "Flourish must land on the existing downbeat");
candidate = original.reject { |event| inFlourish.(event[\beat]) and: {isDecoration.(event)} };
merge = Dictionary.new;
flourishes.do { |event|
    var key = event[\kind].asString ++ ":" ++ event[\beat].round(0.000001).asString;
    merge[key] = event;
};
candidate = (candidate ++ merge.values.asArray).sort { |a,b| a[\beat] < b[\beat] };

// Only ornament events inside the three windows may change.
original.select { |event| inFlourish.(event[\beat]).not or: {isDecoration.(event).not} }.do { |event|
    assert.(candidate.any { |other| event === other }, "A core groove or music event changed");
};
flourishes.do { |event| assert.(inFlourish.(event[\beat]), "Flourish outside its phrase ending") };
assert.(flourishes.size == 21, "Expected twenty-one flourish strokes");
~swiAllEvents = if(mode == "candidate", candidate, original);
controlNotes = original.count { |event| [\kick, \snare, \hat, \ghost].includes(event[\kind]) and: {
    event[\beat] >= 320 and: {event[\beat] < 352}
}};
candidateNotes = candidate.count { |event| [\kick, \snare, \hat, \ghost].includes(event[\kind]) and: {
    event[\beat] >= 320 and: {event[\beat] < 352}
}};
score = ~swiMakeScore.(80, 10);
assert.(output.notNil, "Set SWK_SCORE_OSC for the short listening render");
score.write(output, TempoClock.new(1));
["SWK_EXPORTED", mode, score.endTime, controlNotes, candidateNotes].postln;
0.exit;
)
