// Language-only checks: run with QT_QPA_PLATFORM=offscreen ./bin/sclang -D tests/open-windows.scd
(
var root = thisProcess.nowExecutingPath.dirname.dirname;
var check = { |condition, message| if(condition.not) { Error(message).throw } };
var scoreFile = root +/+ "tracks/open-windows/score.scd";
check.(File.exists(scoreFile), "Open Windows score is missing");
~owSetupOnly = true;
scoreFile.load;
check.(~owBars.size == 168, "Expected the complete 168-bar form");
check.((~owMusicBeats - 672).abs < 0.0001, "Mixed meters must preserve 672 quarter-note beats");
check.(~owBars[96].beats == 3.5, "Middle must enter in 7/8");
check.(~owBars[97].beats == 4.5, "9/8 must answer the 7/8 bar");
check.(~owBars.first.chord.name == "Dmaj9", "Opening needs a clear D-major home");
check.(~owBars.last.chord.name == "D6/9", "Ending must resolve to D major");
check.(~owEvents.select { |e| e.kind == \lead }.any { |e| e.pitch == 78 }, "Hook must expose F-sharp");
~owEvents.do { |e|
    var bar = ~owBars[e.bar];
    check.(e.beat >= bar.start, "Attack before its bar");
    check.(e.beat < (bar.start + bar.beats), "Attack outside its bar");
    check.(e.hold > 0, "Nonpositive note duration");
    if([\lead, \counter, \key, \pad, \bass].includes(e.kind)) {
        check.(bar.chord.allowed.includes(e.pitch % 12), "Unexpected pitch in " ++ bar.chord.name);
        check.(e.pitch.inclusivelyBetween(28, 96), "Pitched event outside intended register");
    };
};
check.(~owEvents.select { |e| e.kind == \bass }.collect(_.beat)
    == ~owEvents.select { |e| e.kind == \kick }.collect(_.beat), "Every bass attack must share a kick");
check.(~owEvents.any { |e| e.kind == \counter and: { ((e.beat * 4).round - (e.beat * 4)).abs > 0.01 } },
    "Counterpoint needs actual quintuplet placement");
check.(~owEvents.select { |e| e.bar >= 164 }.isEmpty, "Leave the final four bars for the release");
check.(~owMakeScore.(16, 8).endTime > (32 * 60 / 116), "Preview must include its full tail");
check.((~owMakeScore.(0,168).endTime-360).abs < 1, "Full arrangement must run approximately six minutes");
~owBars.do { |bar,index|
    check.(~owEvents.count { |e| e.bar == index and: { e.kind == \lead } } <= 2,
        "Keep the revised foreground melody to at most two attacks per bar");
};
["OPEN_WINDOWS_CHECKS_PASSED", ~owBars.size, ~owEvents.size, ~owMusicBeats].postln;
0.exit;
)
