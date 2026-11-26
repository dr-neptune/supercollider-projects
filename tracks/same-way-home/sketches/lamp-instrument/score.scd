// Full instrumental listening draft. SWJ_SCORE_OSC exports through Lamp Reply's score builder.
// SWJ_START_BAR is one-based. SWJ_BARS selects a listening passage.
(
var directory = thisProcess.nowExecutingPath.dirname;
var output = "SWJ_SCORE_OSC".getenv;
var first = ("SWJ_START_BAR".getenv ? "1").asInteger - 1;
var bars = ("SWJ_BARS".getenv ? "160").asInteger;
var priorSetup = ~swiSetupOnly, original, backing, phrases, toneNotes, score, rows;
var begin = first * 4, end = (first + bars) * 4, seconds = 60 / 156;
var bus = 16, group = 1000;
var assert = { |condition, message| if(condition.not) { Error(message).throw } };

assert.(output.notNil, "Set SWJ_SCORE_OSC for the instrumental listening render");
~swiSetupOnly = true;
{ (directory.dirname +/+ "lamp-return/score.scd").load }.protect { ~swiSetupOnly = priorSetup };
original = ~swiAllEvents;
assert.(first >= 0 and: { bars > 0 and: { end <= (~swiBars * 4) } }, "Choose bars within 1..160");
(directory +/+ "flourishes.scd").load;
(directory +/+ "phrases.scd").load;
(directory +/+ "resonator.scd").load;

// Keep selected cloud-synth answers away from the new lead's entrances.
backing = ~swhAddFlourishes.(original).select { |event|
    var kind = event[\kind], at = event[\beat];
    switch(kind,
        \vocal, { false },
        \chop, { false },
        \lead, { (at >= 122 and: { at < 137 }) or: { at >= 194 and: { at < 210 } } },
        \piano, { at >= 282 and: { at < 480 } },
        { true }
    )
};
assert.(backing.every { |event| [\vocal, \chop].includes(event[\kind]).not }, "Vocal event remains");
phrases = ~swhLampPhrases.collect { |row| row ++ [false] };
// Short pitched strikes replace the old chopped syllables at their drum-answer positions.
phrases = phrases ++ original.select { |event| event[\kind] == \chop }.collect { |event|
    var pitch = 62 + ((event[\rate] ? 1).ratiomidi.round.asInteger);
    [event[\beat], pitch, event[\duration].max(0.21), 0.11, 0.13, -0.05, 0.34, true]
};
phrases.do { |row|
    assert.(row[0] >= 0 and: { (row[0] + row[2]) <= 640 and: { row[2] > 0 } }, "Lamp note outside form");
};
toneNotes = phrases.select { |row| row[0] < end and: { (row[0] + row[2]) > begin } };
{
    ~swiAllEvents = backing;
    score = ~swiMakeScore.(first, bars, bus, group);
}.protect { ~swiAllEvents = original };
// The inherited score has fixed buffer IDs. IDs 0–3 were the four vocal recordings.
rows = score.score.reject { |row|
    [\b_allocRead, \b_free].includes(row[1][0]) and: { row[1][1] < 4 }
};
rows = rows.add([0, [\d_recv, ~swhLampDefinition.asBytes]]);
toneNotes.do { |row, index|
    var at = row[0].max(begin), pressure = row[4], short = row[7];
    var hold = (((row[0] + row[2]).min(end) - at) * seconds).max(0.025);
    var attack = if(short, 0.021, 0.035 + (pressure * 0.105));
    var release = if(short, 0.15, 0.18 + (pressure * 0.57));
    var strike = if(short, 0.92, 0.90 - (pressure * 0.58));
    var bow = if(short, 0.08, 0.22 + (pressure * 0.77));
    var bend = if(row[0] < begin, 0, row[5]);
    rows = rows.add([0.12 + ((at - begin) * seconds),
        [\s_new, \swhBowedLamp, 20000 + index, 0, group,
            \out, bus, \sendBus, bus + if(short, 10, 2), \freq, row[1].midicps,
            \hold, hold, \amp, row[3], \pressure, pressure, \bend, bend,
            \pan, if(short, 0.12, -0.03), \attack, attack, \release, release,
            \strike, strike, \bow, bow, \wet, row[6],
            \glide, 0.09 + (pressure * 0.22), \vibrato, 0.025 + (pressure * 0.15),
            \vibDelay, 0.25 + (pressure * 0.18)]]);
};
assert.(rows.every { |row| row[1][0] != \s_new or: { row[1][1] != \swrVocal } }, "Vocal synth scheduled");
score.score = rows;
score.sort;
score.write(output, TempoClock.new(1));
["SWJ_EXPORTED", first + 1, bars, score.endTime, toneNotes.size, ~swhFlourishWindows.size].postln;
0.exit;
)
