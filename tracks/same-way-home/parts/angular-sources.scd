// Render isolated notes for the angular arrangement with this checkout's bin/sclang.
// SWH_ANGULAR_CAPTURE selects the output directory. Uses the existing sfizz presets.
(
var destination = "SWH_ANGULAR_CAPTURE".getenv;
var presets = "SWH_INSTRUMENTS".getenv;
if(destination.isNil) { Error("Set SWH_ANGULAR_CAPTURE to a recording directory.").throw };
~swhAngularCapture = Routine({
    var node, plugin, ready, loaded;
    var takes = [
        [\guitar, "guitar", 50, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 45, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 52, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 53, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 55, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 57, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 58, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 60, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 62, 9, 2600, 3.5, 6.5, 420],
        [\guitar, "guitar", 64, 9, 2600, 3.5, 6.5, 420],
        [\bass, "bass", 26, 1.5, 2200, 0, 0, 700],
        [\bass, "bass", 22, 1.5, 2200, 0, 0, 700],
        [\bass, "bass", 31, 1.5, 2200, 0, 0, 700],
        [\piano, "piano", 64, 1, 6200, 0, 0, 700],
        [\piano, "piano", 69, 1, 6200, 0, 0, 700],
        [\piano, "piano", 74, 1, 6200, 0, 0, 700],
        [\piano, "piano", 77, 1, 6200, 0, 0, 700]
    ];
    s.bootSync;
    SynthDef(\swhAngularSource, { |drive = 1, cutoff = 6000, low = 0, mid = 0, midFreq = 700|
        var raw = VSTPlugin.ar(nil, 2);
        var body = HPF.ar(LeakDC.ar(raw), 35);
        var voiced = BPeakEQ.ar(BLowShelf.ar(body, 130, 0.7, low), midFreq, 0.9, mid);
        var signal = LPF.ar((voiced * drive).tanh / drive.sqrt, cutoff);
        Out.ar(0, signal * 0.5);
    }).add;
    s.sync;
    VSTPlugin.search(s, ["SWH_SFIZZ_VST".getenv], options: (save: false), verbose: false);
    s.recHeaderFormat = "wav";
    s.recSampleFormat = "float";
    takes.do { |take|
        var name = take[0].asString ++ "-" ++ take[2].asString ++ ".wav";
        ready = Condition.new(false);
        node = Synth(\swhAngularSource, [\drive, take[3], \cutoff, take[4],
            \low, take[5], \mid, take[6], \midFreq, take[7]]);
        plugin = VSTPluginController(node);
        plugin.open("sfizz.vst3", editor: false, action: { |controller, success|
            loaded = success; ready.test = true; ready.signal;
        });
        ready.wait;
        if(loaded.not) { Error("sfizz source loading failed").throw };
        ready.test = false;
        plugin.readProgram(presets +/+ (take[1] ++ ".vstpreset"), action: { |controller, success|
            loaded = success; ready.test = true; ready.signal;
        });
        ready.wait;
        if(loaded.not) { Error("Source preset loading failed").throw };
        0.15.wait;
        s.prepareForRecord(destination +/+ name, 2);
        s.sync;
        s.record;
        0.12.wait;
        s.bind { plugin.midi.noteOn(0, take[2], 90) };
        1.15.wait;
        s.bind { plugin.midi.noteOff(0, take[2], 0) };
        0.8.wait;
        s.stopRecording;
        s.sync;
        node.free;
        0.12.wait;
        ("ANGULAR_SOURCE " ++ name).postln;
    };
    ~swhAngularCaptureComplete = true;
    "ANGULAR_CAPTURE_COMPLETE".postln;
}).play(AppClock);
)
