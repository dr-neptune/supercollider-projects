// Same Way Home — cloud articulation audition, bars 9–20 at 116 BPM.
// SWH_CLOUD_SCORE_OSC exports audio events. SWH_CLOUD_VARIANT=control selects the preceding mix.
(
var directory = thisProcess.nowExecutingPath.dirname;
var priorSetup = ~swrSetupOnly, originalEvents, revisedEvents, sourceFiles, baseMakeScore, drumShades;
var definitions, makeScore, output = "SWH_CLOUD_SCORE_OSC".getenv;
var variant = "SWH_CLOUD_VARIANT".getenv ? "cloud";
var setupOnly = ~swcSetupOnly ? false;
~swrSetupOnly = true;
{ (directory +/+ "long-way-remix/score.scd").load }.protect { ~swrSetupOnly = priorSetup };
originalEvents = ~swrAllEvents.copy;
sourceFiles = ~swrFiles.copy;
baseMakeScore = ~swrMakeScore;
// Preserve drum colour when changing the number and order of melodic events.
drumShades = Dictionary.new;
baseMakeScore.(8, 12).score.do { |row|
    var message = row[1], shadeIndex = message.indexOf(\shade);
    if(message[0] == \s_new and: {shadeIndex.notNil}) {
        drumShades[row[0].asCompileString ++ message[1].asString] = message[shadeIndex + 1];
    };
};

definitions = [
    SynthDef(\swcLead, { |out, sendBus, freq = 440, hold = 1.5, amp = 0.15,
        pan = 0, color = 0, wet = 0.9, cutoff = 6200, attack = 0.015, release = 1.8|
        var body = EnvGen.kr(Env([0, 1, 0.80, 0.74, 0],
            [attack, 0.28, (hold - attack - 0.28).max(0.01), release], [-3, -3, 0, -2]), doneAction: 2);
        var bloom = EnvGen.kr(Env([1.4, 0.65, 0.45], [0.4, hold + release], -2));
        var detune = SinOsc.kr([0.17, 0.21], [0, 1.3]).range(0.9985, 1.0015);
        var carrier = SinOsc.ar(freq * detune);
        var modulation = 1 + (SinOsc.ar(freq * 2.001) * bloom * 0.22);
        var round = VarSaw.ar(freq * detune, [0, 0.2], 0.46) * 0.15;
        var tone = RLPF.ar(carrier * modulation + round,
            (freq * (4 + bloom) + 900).clip(900, cutoff), 0.68);
        var signal = HPF.ar((tone * 1.2).tanh / 1.2, 180) * body * amp;
        var chorus = DelayC.ar(signal.reverse, 0.05,
            SinOsc.kr([0.19, 0.15], [0, pi]).range(0.016, 0.025));
        signal = Balance2.ar(signal[0], signal[1], pan);
        Out.ar(out, (signal * 0.58) + (chorus * 0.20));
        Out.ar(sendBus, (signal + (chorus * 0.5)) * wet);
    }),
    SynthDef(\swcBass, { |out, freq = 73.416, amp = 0, level = 1, velocity = 1,
        t_hit = 0, glide = 0.065|
        var hz = Lag.kr(freq, glide);
        var expression = LagUD.kr(amp * level * velocity, 0.018, 1.1);
        var breath = EnvGen.kr(Env.perc(0.015, 2.8, 1, -2), t_hit);
        var fundamental = SinOsc.ar(hz) * 0.82;
        var harmonics = (LFTri.ar(hz * 2, 1) * 0.26) + (VarSaw.ar(hz, 0, 0.35) * 0.10);
        var rounded = RLPF.ar(harmonics, 340 + (breath * 530), 0.75);
        var sound = LeakDC.ar(LPF.ar(((fundamental + rounded) * 1.55).tanh * 0.70, 1900), 0.9995);
        var stereo = Pan2.ar(sound * expression);
        var upper = HPF.ar(Pan2.ar(rounded * expression), 180);
        var halo = DelayC.ar(upper, 0.06,
            SinOsc.kr([0.11, 0.14], [0, pi]).range(0.021, 0.030));
        Out.ar(out, stereo);
        Out.ar(out + 2, (upper + (halo * 0.7)) * 0.48);
    }),
    SynthDef(\swcSpace, { |in, sidechain, out, wet = 0.78, echo = 0.32,
        width = 0.95, gate = 1|
        var source = LPF.ar(HPF.ar(In.ar(in, 2), 180), 6500);
        var activity = Amplitude.kr(Mix(HPF.ar(In.ar(sidechain, 2), 300)) * 0.5, 0.02, 0.3);
        var duck = LagUD.kr((1 / (1 + (activity * 2.5))).clip(0.72, 1), 0.025, 0.5);
        var chorus = DelayC.ar(source.reverse, 0.06,
            SinOsc.kr([0.12, 0.16], [0, pi]).range(0.019, 0.033));
        var echoes = LPF.ar(CombC.ar(source.reverse + (chorus * 0.2), 1,
            (60 / 116) * [0.75, 1.25], [4.2, 5.1]), 4600);
        var room = JPverb.ar(DelayC.ar(source + (chorus * 0.4) + (echoes * 0.16), 0.06, 0.024),
            8.5, 0.36, 1.9, earlyDiff: 0.8, modDepth: 0.3, modFreq: 0.22,
            low: 0.22, mid: 1, high: 0.65);
        var shine = PitchShift.ar(HPF.ar(room, 1200), 0.18, 2) * 0.06;
        var wash = LPF.ar(HPF.ar(room * 1.45 + shine, 240), 6200);
        var signal = ((wash * Lag.kr(wet, 0.5)) + (echoes * Lag.kr(echo, 0.5))
            + (chorus * 0.25)) * duck;
        var center = Mix(signal) * 0.5, sides = (signal[0] - signal[1]) * 0.5 * width;
        var fade = EnvGen.kr(Env.asr(0.02, 1, 10, -3), gate, doneAction: 2);
        Out.ar(out, [center + sides, center - sides] * fade);
    })
];

// Keep this passage's pad voicings, piano notes, drum timing and complete singer.
revisedEvents = originalEvents.reject { |event|
    event[\beat] >= 32 and: {event[\beat] < 80} and: {[\lead, \bass].includes(event[\kind])}
};
[
    [32, 38], [38, 33], [40, 34], [46, 41], [48, 31],
    [55, 38], [60, 41], [64, 38], [71, 33], [75, 38]
].do { |row|
    revisedEvents = revisedEvents.add((kind: \bass, beat: row[0], pitch: row[1],
        duration: 6, amp: 0.10, pan: 0));
};
[
    [32,69,3.6,0.075], [35,76,2.7,0.065], [37.2,74,3.0,0.070],
    [40,77,3.6,0.075], [43,76,3.2,0.065], [46,74,2.8,0.0575],
    [51.05,77,2.5,0.030], [54.05,74,4.5,0.028],
    [64.05,69,3.0,0.032], [67.05,76,2.8,0.030], [70.05,74,5.0,0.029]
].do { |row|
    revisedEvents = revisedEvents.add((kind: \lead, beat: row[0], pitch: row[1],
        duration: row[2], amp: row[3], pan: -0.05, wet: 0.92, attack: 0.015,
        release: 1.8, cutoff: 6200, color: 0));
};
revisedEvents = revisedEvents.sort { |a, b| a[\beat] < b[\beat] };

makeScore = { |mode = "cloud", bus = 16, group = 1000, createGroup = true, nextID, bufferIDs|
    var previous = ~swrAllEvents, score, rows, bassID, setControl;
    if((mode != "cloud") and: {mode != "control"}) { Error("Choose cloud or control").throw };
    ~swrAllEvents = if(mode == "cloud", revisedEvents, originalEvents);
    { score = baseMakeScore.(8, 12, bus, group, createGroup, nextID, bufferIDs) }
        .protect { ~swrAllEvents = previous };
    if(mode == "cloud") {
        setControl = { |message, key, value|
            var index = message.indexOf(key);
            if(index.notNil) { message[index + 1] = value };
        };
        rows = score.score.collect { |row|
            var result = row.copy, message = row[1].copy;
            if(message[0] == \s_new) {
                if(message.includes(\shade)) {
                    setControl.(message, \shade,
                        drumShades[row[0].asCompileString ++ message[1].asString]);
                };
                switch(message[1],
                    \swhRoundBass, {
                        message[1] = \swcBass; bassID = message[2];
                        setControl.(message, \amp, 0);
                    },
                    \swrLead, { message[1] = \swcLead },
                    \swrToneSpace, {
                        message[1] = \swcSpace;
                        setControl.(message, \wet, 0.78); setControl.(message, \echo, 0.32);
                        setControl.(message, \width, 0.95);
                    }
                );
            };
            if(message[0] == \n_set and: {message.includes(\wet)}) {
                setControl.(message, \wet, 0.78); setControl.(message, \echo, 0.32);
                setControl.(message, \width, 0.95);
            };
            result[1] = message; result
        };
        definitions.do { |def| rows = rows.add([0, [\d_recv, def.asBytes]]) };
        // The final bass note releases at the passage boundary, before the room tail.
        rows = rows.add([0.12 + (48 * 60 / 116), [\n_set, bassID, \amp, 0]]);
        score.score = rows; score.sort;
    };
    score
};
~swcMakeScore = makeScore;

~swcPlay = { |mode = "cloud"|
    var owned = s, buffers = [], bus, group, performance, loading, stop, emergency;
    var stopped = false, freed = false, resource, started = 0, finalize, cleanup;
    var previousResource = ~swcResources;
    if((mode != "cloud") and: {mode != "control"}) { Error("Choose cloud or control").throw };
    if(owned.serverRunning and: {owned.options.memSize < 65536}) {
        Error("Use the project restart shortcut to allocate the cloud audition's audio memory.").throw
    };
    if(owned.serverRunning.not) { owned.options.memSize = owned.options.memSize.max(65536) };
    ~swcStop.tryPerform(\value); ~swcLoading.tryPerform(\stop);
    ~swcReady = false; ~swcLastError = nil;
    finalize = {
        if(freed.not) {
            freed = true; buffers.do(_.free); if(bus.notNil) {bus.free};
            if(~swcResources === resource) {~swcResources = nil}; CmdPeriod.remove(emergency);
        };
    };
    cleanup = { if(freed.not) {SystemClock.sched(owned.latency + 0.1, {finalize.(); nil})} };
    stop = { |natural = false|
        if(stopped.not) {
            stopped = true;
            if(performance.notNil and: {(Main.elapsedTime - started) < performance.endTime}) {performance.stop};
            if(group.notNil and: {natural.not}) {owned.sendBundle(owned.latency + 0.03, [\n_free, group.nodeID])};
            if(~swcStop === stop) {~swcStop = nil; ~swcReady = false};
            if(loading !== thisThread) {loading.tryPerform(\stop)};
        }; cleanup.();
    };
    emergency = {stop.value(true)}; CmdPeriod.add(emergency); ~swcStop = stop;
    loading = Routine({
        var deadline;
        try {
            deadline = Main.elapsedTime + 3;
            while {previousResource.notNil and: {~swcResources === previousResource and: {
                Main.elapsedTime < deadline}}} {0.01.wait};
            owned.bootSync;
            if(stopped.not) {
                (~swrAllDefinitions ++ definitions).do { |def| owned.sendMsg(\d_recv, def.asBytes) }; owned.sync;
                if(stopped.not) {
                    bus = Bus.audio(owned, 16); group = Group.head(owned.defaultGroup);
                    buffers = sourceFiles.collect { |path| Buffer.read(owned, path) };
                    resource = (bus: bus, group: group, buffers: buffers); ~swcResources = resource;
                    group.onFree {stop.value(true)}; owned.sync;
                    if(stopped.not) {
                        performance = makeScore.(mode, bus.index, group.nodeID, false,
                            {owned.nextNodeID}, buffers.collect(_.bufnum));
                        started = Main.elapsedTime; performance.play(owned, SystemClock);
                        ~swcReady = true; ["SWC_PLAYING", mode, performance.endTime].postln;
                    };
                };
            };
        } { |error| ~swcLastError = error; stop.value; error.reportError };
    }); ~swcLoading = loading; loading.play(AppClock);
};
if(setupOnly.not) {
    if(output.notNil) {
        var score = makeScore.(variant);
        score.write(output, TempoClock.new(1));
        ["SWC_EXPORTED", variant, score.endTime].postln; 0.exit;
    } {~swcPlay.(variant)};
};
)
