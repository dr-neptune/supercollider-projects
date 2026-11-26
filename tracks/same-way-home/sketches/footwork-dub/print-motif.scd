// Print the approved A-E-D cloud motif with its chorus, delay and JPverb attached.
// SWP_MOTIF_OSC selects an offline OSC score export. See the sample JSON for rendering.
(
var folder = PathName(thisProcess.nowExecutingPath).pathOnly;
var exportPath = "SWP_MOTIF_OSC".getenv;
var beat = 60 / 116;
var events = List.new;
var printBus = 16, sendBus = 18, silentBus = 20;
var printDefinition;

(folder +/+ "../cloud-remix/voices.scd").load;
printDefinition = SynthDef(\swpMotifPrint, { |in = 16, out = 0|
    var signal = In.ar(in, 2);
    var fade = EnvGen.kr(Env.linen(0.02, 8.96, 3, 1, -3), doneAction: 2);
    Out.ar(out, LeakDC.ar(signal) * fade);
});
(~swfDefinitions ++ [printDefinition]).do { |definition|
    events.add([0, [\d_recv, definition.asBytes]]);
};
events.add([0.02, [\g_new, 1000, 0, 0]]);
events.add([0.04, [\s_new, \swfSpace, 1001, 1, 1000,
    \in, sendBus, \sidechain, silentBus, \out, printBus,
    \wet, 0.78, \echo, 0.32, \width, 0.95]]);
events.add([0.05, [\s_new, \swpMotifPrint, 1002, 1, 1000,
    \in, printBus, \out, 0]]);
[
    [0, 69, 3.6, 0.075],
    [3, 76, 2.7, 0.065],
    [5.2, 74, 3, 0.070]
].do { |note, index|
    events.add([0.12 + (note[0] * beat), [\s_new, \swfLead,
        1100 + index, 0, 1000, \out, printBus, \sendBus, sendBus,
        \freq, note[1].midicps, \hold, note[2] * beat, \amp, note[3],
        \pan, -0.05, \attack, 0.015, \release, 1.8, \wet, 0.92,
        \cutoff, 6200]]);
};
events.add([12.045, [\n_free, 1000]]);
events.add([12.05, [\c_set, 0, 0]]);
if(exportPath.isNil) { Error("Set SWP_MOTIF_OSC to export this source print.").throw };
Score(events.asArray.sort { |left, right| left[0] < right[0] }).writeOSCFile(exportPath);
"Cloud motif OSC export complete".postln;
0.exit;
)
