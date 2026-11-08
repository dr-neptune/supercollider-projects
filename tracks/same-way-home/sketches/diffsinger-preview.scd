// Same Way Home — neural DiffSinger preview, 12 bars at 116 BPM, then a long tail.
// Listening experiment: neural singing with audible breath and consonants over the glassy accompaniment.
// Uses "The lamp comes on" backing with sung vocal phrases at bars 5 and 9.
// Evaluate this whole file through the project launcher. C-c r restarts from Emacs.
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var vocalFile = if(file.isNil) { "tracks/same-way-home/parts/diffsinger-vocal.scd".absolutePath } {
    file.absolutePath.dirname +/+ "../parts/diffsinger-vocal.scd"
};
var previousSpace = ~sameWayHomeSpace;
~sameWayHomeLoading.stop;
~sameWayHome.stop;
~swhVocalLoading.stop;
~swhVocalDemo.stop;
s.bind { previousSpace.tryPerform(\release, 0.05) };
~sameWayHomeSpace = nil;
~sameWayHomeLoading = Routine({
    var bpm = 116, tick = 60 / bpm / 4, masterLevel = 0.82;
    var bus, group, space, play, roots, thirds, chords, lead, response, lamp, drums, vocalPlayer;
    var presets = "SWH_INSTRUMENTS".getenv;
    var voices = IdentityDictionary.new, makeVoice, sendNote, alive = true;
    var previousSetupOnly = ~swhVocalSetupOnly;

    if(presets.isNil) { Error("Start Emacs sclang with this project's bin/sclang launcher.").throw };
    s.bootSync;
    // Release the previous reverbs before allocating another pair on the server.
    while { previousSpace.notNil and: { previousSpace.isPlaying } } { 0.02.wait };
    ~swhVocalSetupOnly = true;
    { vocalFile.load }.protect { ~swhVocalSetupOnly = previousSetupOnly };

    // Plugin voices feed the shared room and a separate long string-effect chain.
    // Drive and cabinet filtering give the recorded guitar and bass some weight.
    SynthDef(\swhInstrument, { |out = 0, amp = 0, pan = 0, send = 0.3, drive = 1, cutoff = 6000, stringSend = 0, shaped = 0, t_note = 0|
        var raw = VSTPlugin.ar(nil, 2);
        var body = HPF.ar(LeakDC.ar(raw), 35);
        var driven = (body * drive).tanh / drive.sqrt;
        var signal = LPF.ar(driven, cutoff);
        var noteEnvelope = EnvGen.kr(Env.perc(0.06, 0.72, 1, -3), t_note);
        signal = Balance2.ar(signal[0], signal[1], pan) * Lag.kr(amp, 0.08);
        // Piano doubles acquire a soft entrance and a short, glassy decay.
        signal = signal * (1 - shaped + (shaped * noteEnvelope));
        Out.ar(out, signal);
        Out.ar(out + 2, signal * send);
        Out.ar(out + 4, signal * stringSend);
    }).add;

    SynthDef(\swhKick, { |out = 0, amp = 0.52|
        var pitch = 49 + EnvGen.ar(Env([116, 23, 0], [0.012, 0.085], -5));
        var beater = BPF.ar(WhiteNoise.ar, 2800, 0.7) * EnvGen.ar(Env.perc(0.001, 0.018));
        var env = EnvGen.ar(Env.perc(0.001, 0.23), doneAction: 2);
        Out.ar(out, Pan2.ar(((SinOsc.ar(pitch) + (beater * 0.48)) * 1.6).tanh * env * amp));
    }).add;

    SynthDef(\swhSnare, { |out = 0, amp = 0.36, room = 0|
        var pitch = XLine.ar(275, 172, 0.045);
        var head = (SinOsc.ar(pitch) + (SinOsc.ar(pitch * 1.56) * 0.45))
            * EnvGen.ar(Env.perc(0.001, 0.12));
        var wires = HPF.ar(WhiteNoise.ar, 1250) * EnvGen.ar(Env.perc(0.002, 0.16));
        var hit = ((head + (wires * 1.3)) * 1.7).tanh;
        var walls = DelayC.ar(hit, 0.04, [0.014, 0.023]) * 0.14;
        var reflections = HPF.ar(FreeVerb2.ar(hit, hit, 1, 0.55, 0.48), 260);
        var gate = EnvGen.ar(Env.linen(0.008, 0.115, 0.024));
        var gatedRoom = (reflections * 3.2).tanh * gate * room;
        Line.kr(0, 1, 0.2, doneAction: 2);
        Out.ar(out, (Pan2.ar(hit, -0.08) + walls + gatedRoom) * amp);
    }).add;

    SynthDef(\swhHat, { |out = 0, amp = 0.12, tail = 0.048|
        var strike = WhiteNoise.ar;
        var metal = Mix(BPF.ar(strike, [4310, 5870, 7310, 9460], 0.16));
        var edge = HPF.ar(strike * 0.55, 6800) + (metal * 0.45);
        var env = EnvGen.ar(Env.perc(0.001, tail), doneAction: 2);
        Out.ar(out, Pan2.ar(edge * env * amp, 0.35));
    }).add;
    SynthDef(\swhSpace, { |in, out = 0, tick = 0.13, amp = 0.82, wash = 0.4, gate = 1, echoCutoff = 3300|
        var dry = In.ar(in, 2);
        var send = LPF.ar(HPF.ar(In.ar(in + 2, 2), 200), Lag.kr(echoCutoff, 0.8));
        var times = tick * [2, 3];
        var echo = CombL.ar(send.reverse, times, times, times * 5) * 0.34;
        var roomIn = DelayC.ar(send + echo, 0.03, 0.019);
        var room = FreeVerb2.ar(roomIn[0], roomIn[1], 1, 0.86, 0.57);
        var strings = LPF.ar(HPF.ar(In.ar(in + 4, 2), 220), 5200);
        var chorusTime = SinOsc.kr([0.19, 0.23], [0, pi]).range(0.014, 0.024);
        var chorus = strings + (DelayC.ar(strings.reverse, 0.05, chorusTime) * 0.65);
        var tape = LPF.ar(CombC.ar(chorus.reverse, 1, tick * [3, 5], [4.5, 5.5]), 3400) * 0.28;
        var cloud = JPverb.ar(chorus + tape, t60: 8, damp: 0.35, size: 1.8,
            earlyDiff: 0.75, modDepth: 0.25, modFreq: 0.35,
            low: 0.5, mid: 1, high: 0.55);
        var bloom = LPF.ar((cloud * 2.2).tanh / 2.2, 4800);
        var stringEffects = (chorus - strings) * 0.18 + tape + (bloom * 0.85);
        var fade = EnvGen.kr(Env.asr(0.005, 1, 8.5, -3), gate, doneAction: Done.freeGroup);
        var signal = LeakDC.ar(dry + echo + ((room + stringEffects) * Lag.kr(wash, 0.8)));
        Out.ar(out, Limiter.ar(signal * amp, 0.94, 0.01) * fade);
    }).add;
    s.sync;

    // This is the third section's guitar, bass, drum, and lamp material.
    lead = [[0,12,1.7], [3,19,1.0], [6,14,2.4], [10,24,1.6],
        [14,-1,1.6], [17,26,1.0], [20,14,2.2], [24,19,1.8], [29,13,1.0]];
    response = [[2,26,1.5], [8,19,1.4], [12,24,1.5],
        [16,31,1.1], [22,26,1.5], [27,29,1.5]];
    roots = [38,38,34,34,43,43,38,38];
    thirds = [3,3,4,4,3,3,3,3];
    chords = [[50,57,60,64], [46,53,57,60], [43,50,53,57], [50,57,62,64]];
    // The G-minor passage uses D–F–D. D-minor passages keep the A–E–D motif.
    lamp = [[0,69,74], [12,76,77], [24,74,74]];
    drums = [["X.......x.......","X..............."],
        ["........X.......","........X......."], ["..x...x...x...x.","..x...x...x...x."]];

    bus = Bus.audio(s, 6);
    group = Group.head(s.defaultGroup);
    space = Synth.tail(group, \swhSpace, [\in, bus, \tick, tick, \amp, masterLevel]);
    ~sameWayHomeSpace = space;
    space.onFree {
        alive = false;
        vocalPlayer.stop;
        bus.free;
        if(~sameWayHomeSpace === space) {
            ~sameWayHomeLoading.stop;
            ~sameWayHome.stop;
            ~sameWayHomeSpace = nil;
        };
    };
    play = { |instrument, args| Synth.head(group, instrument, [\out, bus] ++ args) };
    makeVoice = { |name, engine, preset, pan, drive, cutoff, send, stringSend = 0|
        var ready = Condition.new(false), loaded = false;
        var node = Synth.head(group, \swhInstrument,
            [\out, bus, \pan, pan, \drive, drive, \cutoff, cutoff, \send, send, \stringSend, stringSend]);
        var plugin = VSTPluginController(node);
        plugin.open(engine, editor: false, action: { |controller, success|
            loaded = success;
            ready.test = true;
            ready.signal;
        });
        ready.wait;
        if(loaded.not) { Error("Could not load " ++ engine).throw };
        ready.test = false;
        plugin.readProgram(presets +/+ (preset ++ ".vstpreset"), action: { |controller, success|
            loaded = success;
            ready.test = true;
            ready.signal;
        });
        ready.wait;
        if(loaded.not) { Error("Could not load instrument preset " ++ preset).throw };
        voices[name] = (node: node, plugin: plugin, notes: Array.fill(128, 0));
    };
    sendNote = { |name, pitch, hold, velocity = 80|
        var voice = voices[name];
        var serial = voice[\notes][pitch] + 1;
        voice[\notes][pitch] = serial;
        voice[\plugin].midi.noteOff(0, pitch, 0);
        voice[\plugin].midi.noteOn(0, pitch, velocity);
        SystemClock.sched(hold, {
            if(alive and: { (~sameWayHomeSpace === space) and: { voice[\notes][pitch] == serial } }) {
                s.bind { voice[\plugin].midi.noteOff(0, pitch, 0) };
            };
            nil;
        });
    };
    try {
        VSTPlugin.search(s, ["SWH_SURGE_VST".getenv, "SWH_SFIZZ_VST".getenv],
            options: (save: false), verbose: false);
        [
            [\guitar, "sfizz.vst3", "guitar", -0.32, 2.6, 5000, 0.32, 0.75],
            [\counter, "sfizz.vst3", "guitar", 0.48, 1.8, 5600, 0.42, 0.90],
            [\bass, "sfizz.vst3", "bass", 0, 1.5, 2200, 0.05],
            [\lamp, "sfizz.vst3", "piano", 0.12, 1, 3400, 0.8],
            [\swell, "Surge XT.vst3", "swell", 0, 1, 4200, 0.65, 0.80]
        ].do { |spec| makeVoice.valueArray(spec) };
        0.2.wait;
        ~sameWayHome = Routine({
            "Same Way Home — neural DiffSinger preview".postln;
            vocalPlayer = ~swhDiffSingerPhrase.(16 * 60 / bpm, 0.58).play(SystemClock);
            s.bind {
                space.set(\wash, 0.52);
                voices[\guitar][\node].set(\amp, 0.10 * 2.6);
                voices[\counter][\node].set(\amp, 0.035 * 2.5);
                voices[\bass][\node].set(\amp, 0.13 * 3.2);
                voices[\lamp][\node].set(\amp, 0.13 * 3);
                voices[\swell][\node].set(\amp, 0.085);
            };
            12.do { |bar|
                var root = roots.wrapAt(bar), third = thirds.wrapAt(bar);
                var chord = chords.wrapAt(bar.div(2));
                var grid = drums.collect { |part| part.wrapAt(bar) };
                if(bar == 4) {
                    s.bind {
                        voices[\lamp][\node].set(\shaped, 1, \cutoff, 6200,
                            \amp, 0.30, \send, 0.12, \pan, 0.02);
                    };
                };
                16.do { |step|
                    var pairStep = (bar % 2 * 16) + step;
                    var note = lead.detect { |hit| hit[0] == pairStep };
                    var counter = response.detect { |hit| hit[0] == pairStep };
                    var lampNote = lamp.detect { |hit| hit[0] == ((bar % 4 * 16) + step) };
                    s.bind {
                        if(note.notNil) {
                            var pitch = root + if(note[1] == -1, third + 12, note[1]);
                            if(pairStep == 29) { pitch = root + 14 };
                            sendNote.(\guitar, pitch, (note[2] * tick) + 0.32,
                                if([0,14].includes(pairStep), 99, 84));
                        };
                        if(counter.notNil) {
                            var pitch = root + counter[1];
                            // E natural keeps the B-flat counter-line in the D-minor pitch set.
                            if((root == 34) and: { counter[1] == 29 }) { pitch = pitch + 1 };
                            sendNote.(\counter, pitch, (counter[2] * tick) + 0.42, 78);
                        };
                        if([0,6,10].includes(step)) {
                            sendNote.(\bass, root - 12, (tick * if(step == 0, 3.0, 1.4)) + 0.12,
                                if(step == 0, 104, 83));
                        };
                        if((step == 0) and: { bar % 2 == 0 }) {
                            chord.do { |pitch| sendNote.(\swell, pitch, tick * 30, 78) };
                        };
                        if(lampNote.notNil) {
                            var pitch = lampNote[if(root == 43, 2, 1)];
                            voices[\lamp][\node].set(\t_note, 1);
                            sendNote.(\lamp, pitch, 1.1, 72);
                        };
                        if(grid[0][step] != $.) {
                            play.(\swhKick, [\amp, if(grid[0][step] == $X, 0.50, 0.32)]);
                        };
                        if(grid[1][step] != $.) { play.(\swhSnare, [\amp, 0.34, \room, 0.65]) };
                        if(grid[2][step] != $.) { play.(\swhHat, [\amp, 0.065, \tail, 0.045]) };
                    };
                    tick.wait;
                };
            };
            s.bind { space.release };
            "Same Way Home — intro resonance".postln;
        }).play(SystemClock);
    } { |error|
        error.reportError;
        group.free;
    };
}).play(AppClock);
)
