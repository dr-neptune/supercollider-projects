// Same Way Home — angular arrangement. Evaluate with this checkout's bin/sclang.
// Default playback is the full song. C-c C-s stops, and reevaluation replaces it.
// SWH_ANGULAR_SCORE_OSC exports an offline score. Optional START_BAR, BARS and
// REFERENCE controls use the SWH_ANGULAR_ prefix for matched listening excerpts.
// SWH_ANGULAR_BLEND=0 reproduces the exposed cuts. The default adds quiet context.
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var root = if(file.isNil, { "tracks/same-way-home".absolutePath }, { file.dirname.dirname });
var directory = root +/+ "samples/angular";
var oscPath = "SWH_ANGULAR_SCORE_OSC".getenv;
var startBar = ("SWH_ANGULAR_START_BAR".getenv ? "1").asInteger;
var bars = ("SWH_ANGULAR_BARS".getenv ? "72").asInteger;
var reference = "SWH_ANGULAR_REFERENCE".getenv == "1";
var blend = ("SWH_ANGULAR_BLEND".getenv ? "0.26").asFloat.clip(0, 1);
var beat = 60 / 116, leadIn = 0.15;
var foregroundGain = 2.7;
var release = if(startBar + bars == 73, 9.5, 5.5);
var from = (startBar - 1) * 4 * beat, duration = bars * 4 * beat;
var paths = [directory +/+ "backing.wav"];
var sources = IdentityDictionary.new, buffers = List.new;
var events = List.new, definitions, groupId, mixerId, nextId, bus, busIndex, score;
var ownerGroup, ownerPlayer, alive = true;
var addEvent, addSlice, addBacking, addGap, pickSource, phrases, harmonies, play;
var offlineId = 1000;

if((startBar < 1) or: { (bars < 1) or: { startBar + bars > 73 } }) {
    Error("Angular passage must lie within bars 1–72.").throw;
};
PathName(directory).files.sort { |a,b| a.fileName < b.fileName }.do { |path|
    if(path.extension == "wav" and: { path.fileName != "backing.wav" }) {
        paths = paths.add(path.fullPath);
    };
};
paths.do { |path, index|
    if(File.exists(path).not) { Error("Missing angular source: " ++ path).throw };
    sources[PathName(path).fileNameWithoutExtension.asSymbol] = index;
};
if(sources['guitar-50'].isNil or: { sources['piano-64'].isNil }) {
    Error("Prepare the angular instrument sources before playing this score.").throw;
};

definitions = [
    SynthDef(\swhAngularSlice, { |out, buf, start = 0, duration = 0.2, rate = 1,
        amp = 0.1, pan = 0, send = 0.08, edge = 0.004, color = 0|
        var signal = PlayBuf.ar(2, buf, BufRateScale.kr(buf) * rate,
            startPos: start * BufSampleRate.kr(buf));
        var fade = edge.min(duration * 0.2);
        var env = EnvGen.ar(Env.linen(fade, (duration - (fade * 2)).max(0), fade), doneAction: 2);
        signal = Select.ar(color, [signal, LPF.ar(HPF.ar(signal, 120), 1800)]);
        signal = Balance2.ar(signal[0], signal[1], pan) * env * amp;
        Out.ar(out, signal);
        Out.ar(out + 2, signal * send);
    }),
    SynthDef(\swhAngularImpact, { |out, amp = 0.10, pan = 0, tone = 170, send = 0.1|
        var head, wires, signal;
        RandSeed.ir(1, 1975);
        head = SinOsc.ar(XLine.ar(tone * 1.5, tone, 0.025))
            * EnvGen.ar(Env.perc(0.001, 0.08));
        wires = BPF.ar(WhiteNoise.ar, 2300, 0.8)
            * EnvGen.ar(Env.perc(0.001, 0.10), doneAction: 2);
        signal = Pan2.ar((head + (wires * 0.7)).tanh * amp, pan);
        Out.ar(out, signal);
        Out.ar(out + 2, signal * send);
    }),
    SynthDef(\swhAngularMix, { |in, out = 0, level = 1, gate = 1|
        var dry = In.ar(in, 2);
        var source = HPF.ar(In.ar(in + 2, 2), 200);
        var echo = CombC.ar(source.reverse, 1, [0.19397, 0.32328], 1.1) * 0.10;
        var room = JPverb.ar(source + echo, 3.8, 0.55, 1.4, high: 0.35);
        var env = EnvGen.kr(Env.asr(0.003, 1, 0.1), gate, doneAction: Done.freeGroup);
        var signal = LeakDC.ar(dry + echo + (LPF.ar(room, 4100) * 0.25));
        Out.ar(out, Limiter.ar(signal, 0.89, 0.005) * Lag.kr(level, 0.001) * env);
    })
];

// Fields are beat, instrument, pitch slot, duration in beats, amplitude, pan,
// source offset in seconds, reverse flag, and room send. The phrases are written
// independently, including their rests and changes of articulation.
phrases = [
    [
        [0, \guitar, 0, 0.39, 0.14, -0.18, 0, 0, 0.04],
        [0.625, \piano, 0, 0.174, 0.095, 0.30, 0, 0, 0.04],
        [1, \guitar, 2, 0.087, 0.13, -0.1, 0, 0, 0.03],
        [1.125, \guitar, 2, 0.087, 0.10, 0.05, 0, 0, 0.03],
        [1.25, \guitar, 2, 0.087, 0.08, 0.24, 0.02, 0, 0.03],
        [1.5, \piano, 0, 0.37, 0.12, 0.5, 0.46, 1, 0.16],
        [2, \guitar, 2, 0.637, 0.14, 0, 0.015, 0, 0.10],
        [3.33, \piano, 1, 0.52, 0.10, -0.45, 0.33, 0, 0.12]
    ],
    [
        [0.5, \guitar, 0, 0.20, 0.15, 0.1, 0, 0, 0.03],
        [0.85, \piano, 2, 0.12, 0.10, -0.4, 0.07, 0, 0.05],
        [1.25, \guitar, 1, 0.06, 0.12, -0.2, 0, 0, 0.02],
        [1.34, \guitar, 1, 0.06, 0.10, 0.2, 0.015, 0, 0.02],
        [1.42, \guitar, 2, 0.10, 0.13, 0.35, 0, 0, 0.03],
        [1.95, \piano, 0, 0.19, 0.10, 0.5, 0.48, 1, 0.12],
        [2.375, \guitar, 3, 0.50, 0.13, -0.3, 0.1, 0, 0.06],
        [3.125, \guitar, 2, 0.09, 0.11, 0.3, 0, 0, 0.02],
        [3.31, \piano, 2, 0.42, 0.11, 0, 0.31, 0, 0.22]
    ],
    [
        [0, \guitar, 2, 0.22, 0.14, -0.25, 0, 0, 0.04],
        [0.375, \piano, 0, 0.12, 0.10, 0.45, 0, 0, 0.03],
        [0.75, \guitar, 3, 0.09, 0.12, -0.4, 0, 0, 0.04],
        [0.98, \guitar, 3, 0.07, 0.11, 0.1, 0, 0, 0.04],
        [1.13, \guitar, 3, 0.055, 0.09, 0.4, 0, 0, 0.02],
        [1.75, \piano, 2, 0.5, 0.11, 0.4, 0.58, 1, 0.22],
        [2.625, \guitar, 0, 0.29, 0.15, -0.1, 0, 0, 0.03],
        [3.06, \piano, 1, 0.16, 0.1, -0.5, 0.15, 0, 0.06],
        [3.5, \guitar, 2, 0.22, 0.15, 0.15, 0.25, 0, 0.10]
    ],
    [
        [0.15, \piano, 1, 0.42, 0.11, -0.4, 0.32, 0, 0.15],
        [0.875, \guitar, 1, 0.1, 0.13, 0.3, 0, 0, 0.03],
        [1.0, \guitar, 1, 0.075, 0.10, -0.2, 0.01, 0, 0.03],
        [1.23, \piano, 0, 0.13, 0.1, 0.4, 0, 0, 0.04],
        [1.75, \guitar, 2, 1.05, 0.15, -0.05, 0, 0, 0.18],
        [3.0, \piano, 2, 0.43, 0.1, 0.45, 0.52, 1, 0.18]
    ]
];
harmonies = [
    (guitar: [45,52,50,57], piano: [64,69,74], bass: 26),
    (guitar: [46,52,50,53], piano: [64,69,74], bass: 22),
    (guitar: [43,50,57,58], piano: [62,69,77], bass: 31),
    (guitar: [45,52,50,60], piano: [64,69,74], bass: 26)
];

play = {
    nextId = if(oscPath.notNil, { { offlineId = offlineId + 1 } }, { { s.nextNodeID } });
    groupId = nextId.value;
    mixerId = nextId.value;
    bus = if(oscPath.notNil, 16, { Bus.audio(s, 4) });
    busIndex = if(oscPath.notNil, bus, { bus.index });
    paths.do { |path, index|
        buffers.add(if(oscPath.notNil, index, { s.bufferAllocator.alloc }));
    };
    addEvent = { |absoluteTime, message|
        events.add([leadIn + absoluteTime - from, message]);
    };
    addSlice = { |time, key, sourceStart, length, amp = 0.1, pan = 0, rate = 1, send = 0.08|
        var start = time.max(from), end = (time + length).min(from + duration);
        if(end > start) {
            var offset = sourceStart + ((start - time) * rate);
            addEvent.(start, [\s_new, \swhAngularSlice, nextId.value, 0, groupId,
                \out, busIndex, \buf, buffers[sources[key]], \start, offset,
                \duration, end - start, \rate, rate,
                \amp, amp * if(key == \backing, 1, foregroundGain),
                \pan, pan * if(blend > 0, 0.7, 1), \send, send]);
        };
    };
    addBacking = { |startBeat, endBeat, amp = 1, color = 0|
        var start = (startBeat * beat).max(from);
        var ending = (endBeat * beat).min(from + duration
            + if(startBar + bars == 73, 8.5, 0));
        if(ending > start) {
            addEvent.(start, [\s_new, \swhAngularSlice, nextId.value, 0, groupId,
                \out, busIndex, \buf, buffers[sources[\backing]], \start, start,
                \duration, ending - start, \amp, amp, \send, 0, \color, color]);
        };
    };
    addGap = { |time, length, floor = 0|
        if(time >= from and: { time + length <= (from + duration) }) {
            addEvent.(time, [\n_set, mixerId, \level, floor]);
            addEvent.(time + length, [\n_set, mixerId, \level, 1]);
        };
    };
    pickSource = { |instrument, pitch|
        var choices = switch(instrument,
            \guitar, [45,50,52,53,55,57,58,60,62,64],
            \bass, [22,26,31], \piano, [64,69,74,77]);
        var nearest = choices.minItem { |note| (note - pitch).abs };
        [(instrument.asString ++ "-" ++ nearest).asSymbol, (pitch - nearest).midiratio];
    };

    if(reference) {
        addBacking.(0, 304);
    } {
        [[0,48,1], [112,128,1], [128,144,0.65], [208,240,1],
            [240,256,0.65], [256,272,0.4], [272,304,1]].do { |window|
            addBacking.valueArray(window);
        };
        if(blend > 0) {
            addBacking.(48, 112, blend, 1);
            addBacking.(144, 208, blend, 1);
        };
        (13..52).do { |bar|
            if((bar <= 28) or: { bar >= 37 }) {
                var sectionBar = if(bar <= 28, bar - 13, bar - 37);
                var harmony = harmonies.wrapAt(sectionBar.div(2));
                var phraseIndex = (sectionBar % 4) + if(bar >= 37, 1, 0);
                var baseBeat = (bar - 1) * 4;
                var bassSource = pickSource.(\bass, harmony.bass);
                var intensity = if(bar.inclusivelyBetween(45,48), 1.12, 1);
                phrases.wrapAt(phraseIndex).do { |note|
                    var pitch = harmony[note[1]][note[2]];
                    var source = pickSource.(note[1], pitch);
                    var rate = source[1] * if(note[7] == 1, -1, 1);
                    addSlice.((baseBeat + note[0]) * beat, source[0], note[6],
                        note[3] * beat, note[4] * intensity, note[5], rate, note[8]);
                };
                addSlice.((baseBeat + if(sectionBar.odd, 0.5, 0)) * beat,
                    bassSource[0], 0, 0.32 * beat, 0.15, 0, bassSource[1], 0.02);
                if(sectionBar % 4 != 3) {
                    var hitTime = (baseBeat + 2.75) * beat;
                    if(hitTime >= from and: { hitTime < (from + duration) }) {
                        addEvent.(hitTime, [\s_new, \swhAngularImpact, nextId.value, 0,
                            groupId, \out, busIndex, \amp, 0.10 * foregroundGain, \pan, -0.1]);
                    };
                };
                if(blend == 0) {
                    addGap.((baseBeat + 1.4375) * beat, 0.0625 * beat);
                };
                if(sectionBar % 4 == 3) {
                    addGap.((baseBeat + 3.6) * beat, 0.38 * beat,
                        if((blend > 0) and: { sectionBar % 8 != 7 }, 0.18, 0));
                };
                // Brief glimpses of the captured ensemble preserve the harmonic room.
                if([4,7,10,14].includes(sectionBar)) {
                    addSlice.((baseBeat + 2.25) * beat, \backing,
                        (baseBeat + 2.25) * beat, 0.35 * beat, 0.45, 0, 1, 0);
                };
            };
        };
        [33,35,61,63,65,67].do { |bar, index|
            var time = ((bar - 1) * 4 + 1.5) * beat;
            var harmony = harmonies.wrapAt((bar - 1).div(2));
            var source = pickSource.(\piano, harmony.piano[index % 3]);
            addSlice.(time, source[0], 0.65, 0.25, 0.045, 0.4, source[1].neg, 0.22);
        };
        [36,54,62,66].do { |bar|
            addGap.(((bar - 1) * 4 + 3.75) * beat, 0.20 * beat);
        };
    };
    events = events.sort { |a,b| a[0] < b[0] };
    ~swhAngularEvents = events.asArray;
    if(oscPath.notNil) {
        var setup = definitions.collect { |definition| [0, [\d_recv, definition.asBytes]] };
        paths.do { |path, index| setup = setup.add([0, [\b_allocRead, buffers[index], path]]) };
        setup = setup.add([0.1, [\g_new, groupId, 0, 1]]);
        setup = setup.add([0.1, [\s_new, \swhAngularMix, mixerId, 1, groupId, \in, bus]]);
        events.add([leadIn + duration + release, [\n_free, groupId]]);
        buffers.do { |buffer| events.add([leadIn + duration + release + 0.02, [\b_free, buffer]]) };
        events.add([leadIn + duration + release + 0.05, [0]]);
        score = Score(setup ++ events.asArray);
        score.write(oscPath);
        ("ANGULAR_EVENTS " ++ events.size ++ " DURATION " ++ duration).postln;
        0.exit;
    } {
        ownerGroup = Group.basicNew(s, groupId);
        ownerGroup.register;
        ~swhAngularGroup = ownerGroup;
        ownerGroup.onFree {
            alive = false;
            ownerPlayer.tryPerform(\stop);
            buffers.do { |buffer| s.sendMsg(\b_free, buffer); s.bufferAllocator.free(buffer) };
            bus.free;
            if(~swhAngularGroup === ownerGroup) { ~swhAngularGroup = nil };
        };
        s.sendBundle(nil, [\g_new, groupId, 0, 1],
            [\s_new, \swhAngularMix, mixerId, 1, groupId, \in, busIndex]);
        paths.do { |path,index| s.sendMsg(\b_allocRead, buffers[index], path) };
        s.sync;
        events.add([leadIn + duration + release, [\n_free, groupId]]);
        if(alive) {
            ownerPlayer = Routine({
                var elapsed = 0;
                events.do { |event|
                    (event[0] - elapsed).max(0).wait;
                    s.sendBundle(nil, event[1]);
                    elapsed = event[0];
                };
            }).play(SystemClock);
            ~swhAngularPlayer = ownerPlayer;
            ("Same Way Home — angular arrangement, bars " ++ startBar ++ "–" ++ (startBar + bars - 1)).postln;
        };
    };
};

if(oscPath.notNil) { play.value } {
    ~swhAngularLoading.tryPerform(\stop);
    ~swhAngularPlayer.tryPerform(\stop);
    ~swhAngularGroup.tryPerform(\free);
    ~swhAngularLoading = Routine({
        s.bootSync;
        definitions.do(_.add);
        s.sync;
        play.value;
    }).play(AppClock);
};
)
