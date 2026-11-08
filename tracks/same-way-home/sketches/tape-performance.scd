// Print the global tape layer through actual SooperLooper and Chow Tape.
// Run through tracks/same-way-home/sooperlooper/print-global.py; outputs and cue timing go to its work directory.
(
var root = thisProcess.nowExecutingPath.dirname.dirname;
var work = "SWH_TAPE_WORK".getenv;
var looper = NetAddr("127.0.0.1", 9986), plugin, processor, guitar;
var ready = Condition.new(false), loaded = false;
var cues, settings, trace;
if(work.isNil) { Error("Run this score through sooperlooper/print-global.py").throw };
Server.local.stopAliveThread;
Server.local.addr = NetAddr("127.0.0.1", 59922);
s = Server(\globalTapePrint, NetAddr("127.0.0.1", 59924));
Server.default = s;
s.options.numInputBusChannels = 2;
s.options.numOutputBusChannels = 5;
s.options.sampleRate = 48000;
s.recHeaderFormat = "wav";
s.recSampleFormat = "float";
settings = [[2,1],[15,1],[16,0.30],[17,0.25],[18,0.5],[25,1],[31,1],
    [32,0.30],[33,0.04],[34,0.12],[35,0.05],[36,0.15],[37,0.10],
    [38,1],[39,1],[40,0.05],[41,0.08],[42,0.08],[44,0]];
// [beat, action, loop/level, parameter, value]; beats start at the song's first note.
cues = [
    [48,\hit,0,"trigger"], [48,\hit,1,"trigger"], [48,\reset],
    [48,\set,0,"wet",0.9], [48,\set,1,"wet",0.1], [48,\level,0.6],
    [56,\level,1], [56,\set,1,"wet",0.22], [72,\level,0.7],
    [80,\set,0,"feedback",0.88], [80,\hit,0,"overdub"], [80,\feed,0.12],
    [88,\hit,0,"overdub"], [88,\feed,0], [96,\level,0.9],
    // Double back, bars 27–28: 3 + 1 + 2 + 1.5 + 0.5 beats.
    [104,\level,1.2], [104,\set,1,"wet",0.1],
    [107,\hit,0,"reverse"], [108,\hit,0,"reverse"], [108,\set,0,"wet",0],
    [108,\hit,2,"trigger"], [108,\set,2,"wet",0.9],
    [110,\set,2,"wet",0], [110,\hit,3,"trigger"], [110,\set,3,"wet",0.9],
    [110.75,\hit,3,"trigger"], [111.5,\set,3,"wet",0],
    [111.5,\level,0.8], [111.5,\set,1,"wet",0.18],
    [112,\level,0.6], [112,\set,1,"wet",0.2], [122,\level,0.4], [140,\level,0.25],
    [144,\hit,0,"trigger"], [144,\set,0,"wet",0.9],
    [144,\set,1,"wet",0.1], [144,\level,0.8], [160,\level,0.9],
    [160,\set,1,"wet",0.2], [176,\level,0.7],
    [180,\hit,1,"reverse"], [181,\hit,1,"reverse"],
    // Guitar keeps rolling, preserving the G-minor phase at bar 49.
    [184,\set,0,"wet",0.25], [186,\set,0,"wet",0.9],
    [188,\set,0,"wet",0.25], [190,\set,0,"wet",0.9],
    // The lamp answers, bars 49–52: 5 + 3 + 3 + 5 beats.
    [192,\level,1.4], [192,\set,0,"wet",0.9], [192,\set,1,"wet",0],
    [197,\set,0,"wet",0], [197,\hit,2,"trigger"], [197,\set,2,"wet",0.9],
    [197,\hit,2,"reverse"], [197.25,\hit,2,"reverse"],
    [200,\set,2,"wet",0], [200,\hit,1,"trigger"],
    [200,\set,1,"wet",0.9], [200,\level,1.3],
    [203,\set,1,"wet",0], [203,\set,0,"wet",0.9], [203,\level,1.4],
    [206,\set,0,"wet",0], [206,\hit,3,"trigger"], [206,\set,3,"wet",0.9],
    [206.75,\hit,3,"trigger"], [207.5,\set,3,"wet",0.3],
    [208,\set,3,"wet",0], [208,\set,1,"wet",0.2], [208,\level,0.7],
    [224,\level,0.4], [240,\set,1,"wet",0], [240,\loadEnding],
    [242,\hit,1,"trigger"], [242,\set,1,"wet",0.3], [242,\level,0.6],
    [256,\set,1,"feedback",0.92], [256,\set,1,"use_feedback_play",1], [256,\level,0.5],
    [270,\level,0.3], [280,\level,0.25], [280,\set,1,"feedback",0.85],
    [286,\level,0]
];
s.waitForBoot {
    SynthDef(\swhGlobalTapeFeed, { |buf, amp = 0, t_reset = 0|
        var signal = PlayBuf.ar(2, buf, BufRateScale.kr(buf), t_reset, loop: 1);
        Out.ar(3, signal * Lag.kr(amp, 0.01));
    }).add;
    SynthDef(\swhGlobalTapeMarker, { Out.ar(2, Impulse.ar(0)); FreeSelf.kr(Impulse.kr(0)) }).add;
    SynthDef(\swhGlobalTapeProcessor, { |level = 0|
        var input = LPF.ar(HPF.ar(SoundIn.ar([0,1]), 170), 5800);
        var tape = VSTPlugin.ar(input, 2);
        Out.ar(0, LeakDC.ar(tape) * Lag.kr(level, 0.035));
    }).add;
    s.sync;
    guitar = Buffer.read(s, root +/+ "samples/tape/guitar-loop.wav");
    VSTPlugin.search(s, ["SWH_CHOWTAPE_VST".getenv], options: (save: false), verbose: false);
    processor = Synth(\swhGlobalTapeProcessor);
    plugin = VSTPluginController(processor);
    plugin.open("CHOWTapeModel.vst3", editor: false, action: { |controller, success|
        loaded = success; ready.test = true; ready.signal;
    });
    ready.wait;
    if(loaded.not) { Error("Could not load Chow Tape").throw };
    settings.do { |pair| plugin.set(pair[0], pair[1]) };
    s.sync;
    OSCdef(\globalTapeStart, {
        Routine({
            var feed, origin, beat = 60 / 116;
            feed = Synth(\swhGlobalTapeFeed, [\buf, guitar]);
            s.prepareForRecord(work +/+ "raw-tape.wav", 3);
            s.sync; s.record; 0.2.wait;
            origin = Main.elapsedTime + s.latency;
            trace = File(work +/+ "cue-times.tsv", "w");
            trace.write("beat\taction\tactual_seconds\n");
            s.sendBundle(s.latency, [\s_new, \swhGlobalTapeMarker, -1, 0, 1]);
            cues.do { |cue|
                SystemClock.schedAbs(origin + (cue[0] * beat), {
                    trace.write(cue[0].asString ++ "\t" ++ cue[1].asString ++ "\t"
                        ++ (Main.elapsedTime - origin).asString ++ "\n");
                    switch(cue[1],
                        \hit, { looper.sendMsg("/sl/" ++ cue[2] ++ "/hit", cue[3]) },
                        \set, { looper.sendMsg("/sl/" ++ cue[2] ++ "/set", cue[3], cue[4].asFloat) },
                        \level, { s.sendMsg(\n_set, processor.nodeID, \level, cue[2]) },
                        \feed, { s.sendMsg(\n_set, feed.nodeID, \amp, cue[2]) },
                        \reset, { s.sendMsg(\n_set, feed.nodeID, \t_reset, 1) },
                        \loadEnding, { looper.sendMsg("/sl/1/load_loop",
                            root +/+ "samples/tape/global-vowel-ending.wav",
                            "osc.udp://127.0.0.1:59920", "/tape/error") }
                    );
                    nil;
                });
            };
            ((288 * beat) + 9).wait;
            s.stopRecording; s.sync; trace.close;
            looper.sendMsg("/sl/0/save_loop", root +/+ "samples/tape/global-guitar-renewed.wav",
                "wav", "little", "osc.udp://127.0.0.1:59920", "/tape/error");
            0.3.wait;
            "GLOBAL_TAPE_PRINT_COMPLETE".postln;
            s.quit; 0.3.wait; 0.exit;
        }).play(SystemClock);
    }, '/tape/start');
    File.use(work +/+ "ready", "w", { |f| f.write("ready") });
};
)
