// Same Way Home — 40-second shoegaze / footwork / dub transformation.
// Evaluate this saved file to play. SWT_SCORE_OSC exports the same performance.
(
var directory = thisProcess.nowExecutingPath.dirname;
var track = directory.dirname.dirname, project = track.dirname.dirname;
var files, definitions, makeScore, beatSeconds = 60 / 156;
var output = "SWT_SCORE_OSC".getenv, setupOnly = ~swtSetupOnly ? false;

(directory.dirname +/+ "long-way-remix/voices.scd").load;
(directory.dirname +/+ "cloud-remix/voices.scd").load;
(project +/+ "instruments/synthetic-drums.scd").load;
(directory +/+ "voices.scd").load;
(directory +/+ "rhythm.scd").load;
definitions = ~swrDefinitions ++ ~swfDefinitions ++ ~swtDefinitions;
[\swhCircuitKick, \swhCircuitSnare, \swhCircuitHat, \swhCircuitGhost].do { |name|
    definitions = definitions.add(SynthDescLib.global.at(name).def);
};
files = [track +/+ "samples/same-way-home-diffsinger.wav",
    track +/+ "samples/footwork-dub/cloud-motif-wet.wav"];
files.do { |file| if(File.exists(file).not) { Error("Missing sample " ++ file).throw } };
~swtBpm = 156; ~swtFiles = files; ~swtAllDefinitions = definitions;

makeScore = { |bus = 16, group = 1000, createGroup = true, nextID, bufferIDs|
    var rows = List.new, serial = 10000, allocate, append, buffers, ids = (), performance;
    var at = { |beat| 0.12 + (beat * beatSeconds) };
    allocate = nextID ?? { { serial = serial + 1; serial } };
    append = { |time, message| rows.add([time, message]) };
    buffers = bufferIDs ? [0, 1];
    if(buffers.size != 2) { Error("Voice and wet melody buffers are required").throw };
    [\bass, \drums, \tone, \voice, \dub, \master].do { |name| ids[name] = allocate.() };
    definitions.do { |def| append.(0, [\d_recv, def.asBytes]) };
    if(bufferIDs.isNil) { files.do { |path, i| append.(0, [\b_allocRead, buffers[i], path]) } };
    if(createGroup) { append.(0.02, [\g_new, group, 0, 0]) };
    [
        [\s_new, \swfBass, ids[\bass], 1, group, \out, bus, \amp, 0],
        [\s_new, \swrDrumSpace, ids[\drums], 1, group,
            \in, bus + 4, \sendIn, bus + 6, \out, bus],
        [\s_new, \swfSpace, ids[\tone], 1, group,
            \in, bus + 2, \sidechain, bus, \out, bus, \wet, 0.65, \echo, 0.18],
        [\s_new, \swrVocalSpace, ids[\voice], 1, group,
            \in, bus + 8, \out, bus, \wet, 0.72],
        [\s_new, \swtDub, ids[\dub], 1, group,
            \in, bus + 10, \out, bus, \level, 0.28],
        [\s_new, \swrMaster, ids[\master], 1, group,
            \in, bus, \out, 0, \gain, 4.0, \release, 5.3]
    ].do { |message, index| append.(0.04 + (index * 0.002), message) };

    // Slow suspended harmony survives the changing rhythmic foreground.
    [
        [0, 15, [53, 57, 60, 64], 0.035],
        [14, 12, [53, 57, 62, 65], 0.030],
        [25, 20, [53, 57, 62, 67], 0.030],
        [56, 18, [53, 57, 62, 67], 0.028],
        [74, 13, [53, 57, 60, 64, 67], 0.027]
    ].do { |chord|
        chord[2].do { |pitch, i|
            append.(at.(chord[0]), [\s_new, \swrPad, allocate.(), 0, group,
                \out, bus, \freq, pitch.midicps, \hold, (chord[1] * beatSeconds) - 0.9,
                \amp, chord[3], \pan, (i - 1.5) * 0.15, \attack, 0.9, \release, 1.8]);
        };
    };
    // Connected bass notes retain the rounded, slowly decaying cloud treatment.
    [[0, 38, 0.095], [14, 34, 0.11], [25, 31, 0.125], [38, 38, 0.12],
        [56, 31, 0.12], [74, 41, 0.11], [82, 36, 0.10]].do { |note|
        append.(at.(note[0]), [\n_set, ids[\bass], \freq, note[1].midicps,
            \amp, note[2], \t_hit, 1]);
    };
    [46, 87].do { |beat| append.(at.(beat), [\n_set, ids[\bass], \amp, 0]) };

    // The opening print contains the accepted lead's chorus, delay and reverb.
    append.(at.(0), [\s_new, \swtSlice, allocate.(), 0, group,
        \out, bus, \sendBus, bus + 10, \buf, buffers[1],
        \position, 0, \hold, 6.25, \amp, 0.22, \wet, 0.10]);
    // Recut the printed A-E-D phrase; overlapping tails become part of each cut.
    [
        [24, 0.20, 0.32, 0.19, -0.3, 0.25],
        [27.5, 1.80, 0.42, 0.18, 0.25, 0.38],
        [29 + (1/3), 2.95, 0.56, 0.20, -0.16, 0.22],
        [33, 1.80, 0.70, 0.16, 0.18, 0.26],
        [36.75, 0.20, 0.28, 0.17, -0.24, 0.22],
        [39 + (2/3), 2.95, 0.58, 0.19, 0.2, 0.42],
        [43.5, 4.10, 0.82, 0.20, -0.15, 0.55],
        [47, 2.95, 0.31, 0.28, 0.18, 0.96],
        [56, 0.20, 1.10, 0.18, -0.2, 0.22],
        [61, 1.80, 1.0, 0.15, 0.15, 0.20],
        [80, 2.95, 1.25, 0.16, -0.12, 0.45],
        [86, 4.10, 0.72, 0.20, 0.2, 0.80]
    ].do { |cut|
        append.(at.(cut[0]), [\s_new, \swtSlice, allocate.(), 0, group,
            \out, bus, \sendBus, bus + 10, \buf, buffers[1],
            \position, cut[1], \hold, cut[2], \amp, cut[3],
            \pan, cut[4], \wet, cut[5]]);
    };

    ~swtRhythm.do { |event|
        var kind = event[\kind], message;
        if(kind == \chop) {
            message = [\s_new, \swtSlice, allocate.(), 0, group,
                \out, bus, \sendBus, bus + 10, \buf, buffers[0],
                \position, event[\position], \rate, event[\rate] ? 1,
                \hold, event[\duration], \amp, event[\amp],
                \pan, event[\pan], \wet, event[\wet] ? 0.30];
        } {
            var instrument = (kick: \swhCircuitKick, snare: \swhCircuitSnare,
                hat: \swhCircuitHat, ghost: \swhCircuitGhost)[kind];
            if(instrument.isNil) { Error("Unknown rhythm kind " ++ kind).throw };
            message = [\s_new, instrument, allocate.(), 0, group,
                \out, bus + 4, \roomBus, bus + 10,
                \amp, event[\amp], \hold, event[\duration], \pan, event[\pan],
                \rate, event[\rate] ? 1, \send, event[\wet] ? 0.12];
        };
        append.(at.(event[\beat]), message);
    };
    // Expose the dub return during the hole, then tuck it behind the intact voice.
    [[44, 0.48, 0.76, 4400], [48, 0.64, 0.78, 2700],
        [54, 0.44, 0.68, 3900], [60, 0.24, 0.58, 3300],
        [85, 0.42, 0.72, 2800]].do { |state|
        append.(at.(state[0]), [\n_set, ids[\dub], \level, state[1],
            \feedback, state[2], \cutoff, state[3]]);
    };
    // Restore the first complete sung phrase at its original pitch and timing.
    append.(at.(62), [\s_new, \swrVocal, allocate.(), 0, group,
        \out, bus + 8, \buf, buffers[0], \position, 1.78,
        \hold, 7.75, \amp, 1.08, \attack, 0.03, \release, 0.30]);

    append.(34.2, [\n_set, ids[\master], \gate, 0]);
    append.(39.65, [\n_free, group]);
    if(bufferIDs.isNil) { buffers.do { |buf| append.(39.8, [\b_free, buf]) } };
    append.(40, [0]);
    performance = Score.new; performance.score = rows.asArray; performance.sort;
    performance
};
~swtMakeScore = makeScore;

// Live playback owns exactly one group and two buffers, including interrupted loads.
~swtPlay = {
    var owned = s, buffers = [], bus, group, performance, loading, stop, emergency;
    var stopped = false, freed = false, started = 0, resource, finalize, scheduleCleanup;
    var previousResource = ~swtResources;
    if(owned.serverRunning and: {owned.options.memSize < 65536}) {
        Error("The remix needs 65536 KB audio memory. Set s.options.memSize = 65536 and restart the server.").throw
    };
    if(owned.serverRunning.not) { owned.options.memSize = owned.options.memSize.max(65536) };
    ~swtStop.tryPerform(\value); ~swtLoading.tryPerform(\stop);
    ~swtReady = false; ~swtLastError = nil;
    finalize = {
        if(freed.not) {
            freed = true; buffers.do(_.free); if(bus.notNil) { bus.free };
            if(~swtResources === resource) { ~swtResources = nil };
            CmdPeriod.remove(emergency);
        };
    };
    scheduleCleanup = {
        if(freed.not) { SystemClock.sched(owned.latency + 0.1, { finalize.(); nil }) };
    };
    stop = { |natural = false|
        if(stopped.not) {
            stopped = true;
            if(performance.notNil and: {(Main.elapsedTime - started) < performance.endTime}) { performance.stop };
            if(group.notNil and: {natural.not}) { owned.sendBundle(owned.latency + 0.03, [\n_free, group.nodeID]) };
            if(~swtStop === stop) { ~swtStop = nil; ~swtReady = false };
            if(loading !== thisThread) { loading.tryPerform(\stop) };
        };
        scheduleCleanup.();
    };
    emergency = { stop.value(true) };
    CmdPeriod.add(emergency); ~swtStop = stop;
    loading = Routine({
        var deadline;
        try {
            deadline = Main.elapsedTime + 3;
            while {previousResource.notNil and: {~swtResources === previousResource and: {
                Main.elapsedTime < deadline
            }}} { 0.01.wait };
            owned.bootSync;
            if(stopped.not) {
                definitions.do { |def| owned.sendMsg(\d_recv, def.asBytes) }; owned.sync;
                if(stopped.not) {
                    bus = Bus.audio(owned, 16); group = Group.head(owned.defaultGroup);
                    buffers = files.collect { |path| Buffer.read(owned, path) };
                    resource = (server: owned, bus: bus, group: group, buffers: buffers);
                    ~swtResources = resource; group.onFree { stop.value(true) };
                    owned.sync;
                    if(stopped.not) {
                        performance = makeScore.(bus.index, group.nodeID, false,
                            { owned.nextNodeID }, buffers.collect(_.bufnum));
                        started = Main.elapsedTime; performance.play(owned, SystemClock);
                        ~swtReady = true;
                        ["SWT_PLAYING", performance.endTime].postln;
                    };
                };
            };
        } { |error| ~swtLastError = error; stop.value; error.reportError };
    });
    ~swtLoading = loading; loading.play(AppClock);
};

if(setupOnly.not) {
    if(output.notNil) {
        var score = makeScore.();
        score.write(output, TempoClock.new(1));
        ["SWT_EXPORTED", score.endTime, ~swtRhythm.size].postln;
        0.exit;
    } { ~swtPlay.() };
};
)
