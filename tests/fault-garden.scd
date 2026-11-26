// Full-song arrangement contract, run against the frozen take by bin/studio.
(
var root = thisProcess.nowExecutingPath.dirname.dirname +/+ "tracks/fault-garden";
var parts = root +/+ "parts";
var voices = (parts +/+ "full-song-voices.scd").load;
var breaks = (parts +/+ "full-song-breaks.scd").load;
var approved = (parts +/+ "crossed-hooks-minor-turn-voices.scd").load;
var approvedBreak = (parts +/+ "held-chorus-breaks.scd").load;
var hookVariants = (0..7) ++ [4, 5, 6, 7];
var require = { |condition, message| if(condition.not) { Error(message).throw } };
var hook, bassFeature, firstE, finalE, minorTurn, drumCount = 0;
var strings = (parts +/+ "full-song-snare-strings.scd").load;
var harmonic = (parts +/+ "full-song-bass-reflection.scd").load;
var stairwell = (parts +/+ "full-song-stairwell.scd").load;
var printFile = SoundFile.openRead(root +/+ "samples/stairwell/snare-stairwell.wav");

voices.do { |note|
    var onset = note[0], hold = note[1], positions = note[7];
    require.((onset >= 0) and: { (onset + hold) <= 352 }, "Synth gate outside the 88-bar form");
    require.(hold > 0 and: { positions[0][0] == 0 }, "Missing attack point or positive gate");
    positions.do { |point, index|
        require.(point[0] < hold, "Control waypoint crosses the note's gate-off");
        if(index > 0) { require.(point[0] > positions[index - 1][0], "Unordered control waypoints") };
    };
};

hook = voices.select { |note| (note[0] >= 32) and: { note[0] < 80 } };
approved = approved.collect { |note|
    var placed = note.copy;
    placed[0] = note[0] + 32;
    placed
};
require.(hook.asCompileString == approved.asCompileString, "First hook no longer matches Minor Turn");

88.do { |bar|
    var hits = breaks[\hits].(bar);
    hits.do { |hit, index|
        require.((hit[0] >= 0) and: { hit[0] < 4 }, "Break slice onset crosses its bar line");
        if(index > 0) { require.(hit[0] >= hits[index - 1][0], "Unordered break slices") };
    };
    drumCount = drumCount + hits.size;
    if(bar.inclusivelyBetween(8, 19)) {
        require.(hits.asCompileString == approvedBreak[\hits].(hookVariants[bar - 8]).asCompileString,
            "First hook break edit changed");
    };
    if(bar.inclusivelyBetween(48, 55)) {
        require.(hits.every { |hit| hit[3] < 0 }, "Breakdown should only use reversed room tails");
    };
    if(bar >= 82) { require.(hits.isEmpty, "Break returns after the outro drop") };
};
require.(drumCount > 0, "Arrangement has no drums");

bassFeature = voices.select { |note| note[0].inclusivelyBetween(80, 143.99) and: { note[2] < 60 } };
require.(bassFeature.size > 32, "Missing bass feature phrases");
firstE = voices.any { |note| (note[0] == 80) and: { note[2] == 40 } };
finalE = voices.any { |note| (note[0] == 320) and: { note[2] == 40 } };
require.(firstE and: finalE, "Expected a low E on both exposed resolutions");
minorTurn = voices.any { |note|
    (note[2] == 61) and: { note[7].any { |point|
        ((note[0] + point[0] - 318).abs < 0.00001) and: { point[1] == -100 }
    } }
};
require.(minorTurn, "Missing final C-sharp to C-natural turn on bar 80 beat 3");

require.(strings[\cues] == [[189, \t_strings, 1]], "The selected snare return must start on bar 48 beat 2");
require.(harmonic[\cues].size == 1 and: { harmonic[\cues].first.first.inclusivelyBetween(114.60, 116) },
    "The bass harmonic must answer the high B before the next D-sharp");
require.(printFile.notNil and: { printFile.numChannels == 2 and: { printFile.sampleRate == 48000 } },
    "Stairwell print must be 48 kHz stereo");
require.(stairwell.notEmpty, "The final hook has no printed snare edits");
stairwell.do { |hit, index|
    var beat, start, duration, rate, lastFrame;
    # beat, start, duration, rate = hit;
    lastFrame = start + (duration * rate * printFile.sampleRate);
    require.((start.min(lastFrame) >= 0) and: { start.max(lastFrame) < printFile.numFrames },
        "Stairwell slice reads outside the wet print");
    require.(duration > 0 and: { rate != 0 }, "Stairwell slice needs a length and playback rate");
    require.((beat >= 256) and: { (beat + (duration * 170 / 60)) < 318 },
        "Keep the stairwell in the final hook and clear the last minor turn");
    if(index > 0) { require.(beat > stairwell[index - 1][0], "Unordered stairwell slices") };
};
printFile.close;
"FAULT_GARDEN_FORM_OK: 88 bars, % synth notes, % dry break cuts, % stairwell edits"
    .format(voices.size, drumCount, stairwell.size).postln;
0.exit;
)
