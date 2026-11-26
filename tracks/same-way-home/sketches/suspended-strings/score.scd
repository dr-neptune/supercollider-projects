// Same Way Home • electric-string encounter. Evaluate to hear bars 59–68.
// For offline rendering set SWS_SCORE_OSC to the output score path.
// SWS_START_BAR is one-based. SWS_BARS defaults to 10. SWN_LAYER selects mix/lead/backing.
(
var directory = thisProcess.nowExecutingPath.dirname;
var oldSetup = "SWN_SETUP_ONLY".getenv, oldExport = "SWN_SCORE_OSC".getenv;
var output = "SWS_SCORE_OSC".getenv, anchor;
var first = ("SWS_START_BAR".getenv ? "59").asInteger - 1;
var count = ("SWS_BARS".getenv ? "10").asInteger;

{
    "SWN_SETUP_ONLY".setenv("1"); "SWN_SCORE_OSC".unsetenv;
    (directory.dirname +/+ "reflected-arp/score.scd").load;
}.protect {
    "SWN_SETUP_ONLY".setenv(oldSetup); "SWN_SCORE_OSC".setenv(oldExport)
};
(directory +/+ "voices.scd").load;
// Hold the A through the F-to-B-flat turn. The same pitch becomes the major seventh.
anchor = ~swhReflectionNotes.detect { |note| note[\beat] == 255 and: { note[\pitch] == 81 } };
if(anchor.isNil) { Error("Missing high A at the encounter").throw };
anchor[\decay] = 4.4;
anchor[\send] = 0.84;

if(output.notNil) {
    var score = ~swhReflectionScore.(first, count);
    score.write(output, TempoClock.new(1));
    ["SWS_EXPORTED", first + 1, count, score.endTime].postln;
    0.exit
} { if((~swsSetupOnly ? false).not) { ~swhReflectionPlay.(first, count) } };
)
