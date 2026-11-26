// Same Way Home — intimate lamp encounter and changed return, 160 bars.
// Evaluate the saved file. SWI_SCORE_OSC exports; SWI_START_BAR / SWI_BARS select a passage.
(
var directory = thisProcess.nowExecutingPath.dirname;
var track = directory.dirname.dirname, project = track.dirname.dirname;
var definitions, files, makeScore, beatSeconds, dubStates;
var output = "SWI_SCORE_OSC".getenv, setupOnly = ~swiSetupOnly ? false;
var start = ("SWI_START_BAR".getenv ? "1").asInteger - 1;
var count = ("SWI_BARS".getenv ? "160").asInteger;

(directory +/+ "form.scd").load;
(directory +/+ "harmony.scd").load;
(directory +/+ "rhythm.scd").load;
(directory.dirname +/+ "long-way-remix/voices.scd").load;
(directory.dirname +/+ "cloud-remix/voices.scd").load;
(directory.dirname +/+ "footwork-dub/voices.scd").load;
(directory +/+ "voices.scd").load;
(project +/+ "instruments/synthetic-drums.scd").load;
definitions = ~swrDefinitions ++ ~swfDefinitions ++ ~swtDefinitions ++ ~swiFocusDefinitions;
[\swhCircuitKick, \swhCircuitSnare, \swhCircuitHat, \swhCircuitGhost].do { |name|
    definitions = definitions.add(SynthDescLib.global.at(name).def);
};
definitions = definitions.add(SynthDef(\swiPadBus, { |in, out, sendBus, level = 1, focus = 0|
    var sound = In.ar(in, 2) * Lag.kr(level, 1.5);
    var center = Mix(sound) * 0.5;
    var sides = (sound[0] - sound[1]) * 0.5 * (1 - (Lag.kr(focus, 2.4) * 0.78));
    sound = [center + sides, center - sides];
    Out.ar(out, sound * 0.85);
    Out.ar(sendBus, sound * 0.40);
}));
files = ["same-way-home-diffsinger.wav", "same-way-home-lamp-answer.wav",
    "same-way-home-swell-return.wav", "same-way-home-door-echo.wav",
    "tape/global-piano-d5.wav", "footwork-dub/cloud-motif-wet.wav"].collect { |name|
    track +/+ "samples" +/+ name
};
files.do { |path| if(File.exists(path).not) { Error("Missing song source " ++ path).throw } };
beatSeconds = 60 / ~swiBpm;
~swiAllEvents = (~swiTonalEvents ++ ~swiRhythmEvents ++ ~swiVocalEvents).sort { |a, b|
    a[\beat] < b[\beat]
};
~swiFiles = files; ~swiAllDefinitions = definitions;

// Send throws develop across long exits and entrances; the delay runs through every gap.
dubStates = [
    [0,0.25,0.62,3700], [64,0.28,0.64,3900], [208,0.30,0.64,3500],
    [224,0.22,0.56,3200], [240,0.09,0.40,3600], [280,0.12,0.44,3500],
    [296,0.18,0.52,3600], [312,0.24,0.60,3700], [320,0.28,0.64,3900],
    [416,0.30,0.67,3800], [448,0.28,0.64,3800], [544,0.26,0.62,3700],
    [592,0.28,0.64,3500], [624,0.32,0.66,3000]
];

makeScore = { |first = 0, bars = 160, bus = 16, group = 1000,
    createGroup = true, nextID, bufferIDs, initialMixBar|
    var rows = List.new, serial = 10000, allocate, append, buffers;
    var begin, end, finish, section, initialDub, ids = (), performance, bassEvents, carriedBass;
    if(first != first.asInteger or: {bars != bars.asInteger or: {
        first < 0 or: {bars < 1 or: {(first + bars) > ~swiBars}}
    }}) { Error("Choose whole bars within 1..160").throw };
    begin = first * 4; end = (first + bars) * 4;
    finish = 0.12 + ((end - begin) * beatSeconds) + 12;
    allocate = nextID ?? { { serial = serial + 1; serial } };
    append = { |time, message| rows.add([time, message]) };
    buffers = bufferIDs ? Array.series(files.size, 0, 1);
    if(buffers.size != files.size) { Error("Six song buffers are required").throw };
    bassEvents = ~swiAllEvents.select { |event| event[\kind] == \bass };
    carriedBass = bassEvents.select { |event|
        event[\beat] < begin and: {(event[\beat] + event[\duration]) > begin}
    }.last;
    if(bassEvents.any { |event| event[\beat] == begin }) { carriedBass = nil };
    [\bass, \drums, \pad, \tone, \voice, \dub, \master].do { |name| ids[name] = allocate.() };
    definitions.do { |def| append.(0, [\d_recv, def.asBytes]) };
    if(bufferIDs.isNil) { files.do { |path, i| append.(0, [\b_allocRead, buffers[i], path]) } };
    if(createGroup) { append.(0.02, [\g_new, group, 0, 0]) };
    initialMixBar = initialMixBar ? first;
    section = ~swiSections.detect { |part| initialMixBar >= part[\first] and: {initialMixBar < part[\last]} };
    initialDub = dubStates.select { |state| state[0] <= (initialMixBar * 4) }.last;
    [
        [\s_new, \swfBass, ids[\bass], 1, group, \out, bus, \amp, 0],
        [\s_new, \swrDrumSpace, ids[\drums], 1, group,
            \in, bus + 4, \sendIn, bus + 6, \out, bus],
        [\s_new, \swiPadBus, ids[\pad], 1, group,
            \in, bus + 12, \out, bus, \sendBus, bus + 2,
            \level, section[\padLevel], \focus, section[\focus]],
        [\s_new, \swiToneSpace, ids[\tone], 1, group,
            \in, bus + 2, \sidechain, bus, \out, bus,
            \wet, 0.70, \echo, 0.22, \focus, section[\focus]],
        [\s_new, \swiVocalSpace, ids[\voice], 1, group,
            \in, bus + 8, \out, bus, \wet, 0.72, \focus, section[\focus]],
        [\s_new, \swtDub, ids[\dub], 1, group,
            \in, bus + 10, \out, bus, \level, initialDub[1],
            \feedback, initialDub[2], \cutoff, initialDub[3]],
        [\s_new, \swiMaster, ids[\master], 1, group,
            \in, bus, \out, 0, \gain, 3.2, \release, 10, \focus, section[\focus]]
    ].do { |message, index| append.(0.04 + (index * 0.002), message) };
    ~swiSections.do { |part|
        var at = part[\first] * 4;
        if(at >= begin and: {at < end}) {
            var time = 0.12 + ((at - begin) * beatSeconds);
            append.(time, [\n_set, ids[\tone], \focus, part[\focus]]);
            append.(time, [\n_set, ids[\pad], \level, part[\padLevel], \focus, part[\focus]]);
            append.(time, [\n_set, ids[\voice], \focus, part[\focus]]);
            append.(time, [\n_set, ids[\master], \focus, part[\focus]]);
        };
    };
    dubStates.do { |state|
        if(state[0] >= begin and: {state[0] < end}) {
            append.(0.12 + ((state[0] - begin) * beatSeconds),
                [\n_set, ids[\dub], \level, state[1], \feedback, state[2], \cutoff, state[3]]);
        };
    };
    ~swiAllEvents.do { |event|
        var at = event[\beat], kind = event[\kind], noteEnd = (at + event[\duration]).min(end);
        var selected = at >= begin and: {at < end}, elapsed = 0, hold, time, message;
        var amp = event[\amp], pan = event[\pan] ? 0;
        if(at < begin and: {[\pad, \lead, \piano, \vocal, \chop, \motif].includes(kind)}) {
            selected = noteEnd > begin;
            elapsed = (begin - at) * beatSeconds;
        };
        if(kind == \bass and: {at < begin}) { selected = event === carriedBass };
        if(selected) {
            time = 0.12 + ((at - begin).max(0) * beatSeconds);
            hold = ((noteEnd - at.max(begin)) * beatSeconds).max(0.005);
            switch(kind,
                \pad, {
                    var attack = event[\attack] ? 1.2;
                    message = [\s_new, \swrPad, allocate.(), 0, group,
                        \out, bus + 12, \freq, event[\pitch].midicps,
                        \hold, (hold - attack).max(0.01), \amp, amp, \pan, pan,
                        \attack, attack, \release, event[\release] ? 3];
                },
                \lead, {
                    message = [\s_new, \swfLead, allocate.(), 0, group,
                        \out, bus, \sendBus, bus + 2, \freq, event[\pitch].midicps,
                        \hold, hold, \amp, amp, \pan, pan, \wet, event[\wet] ? 0.9,
                        \attack, event[\attack] ? 0.015, \release, event[\release] ? 1.9,
                        \cutoff, 6200];
                },
                \piano, {
                    message = [\s_new, \swrPiano, allocate.(), 0, group,
                        \out, bus, \sendBus, bus + 2, \buf, buffers[4],
                        \freq, event[\pitch].midicps, \hold, hold, \amp, amp,
                        \pan, pan, \wet, event[\wet] ? 0.65];
                },
                \bass, {
                    var superseded = bassEvents.any { |next|
                        next[\beat] > at and: {next[\beat] <= noteEnd}
                    };
                    message = [\n_set, ids[\bass], \freq, event[\pitch].midicps,
                        \amp, amp, \velocity, 1, \level, 1, \t_hit, 1];
                    if(superseded.not and: {noteEnd < end}) {
                        append.(0.12 + ((noteEnd - begin) * beatSeconds),
                            [\n_set, ids[\bass], \amp, 0]);
                    };
                },
                \vocal, {
                    var rate = event[\rate] ? 1;
                    message = [\s_new, \swrVocal, allocate.(), 0, group,
                        \out, bus + 8, \buf, buffers[event[\sample]],
                        \position, (event[\position] ? 0) + (elapsed * rate),
                        \rate, rate, \hold, hold, \amp, amp, \pan, pan];
                },
                { if([\chop, \motif].includes(kind)) {
                    var rate = event[\rate] ? 1;
                    message = [\s_new, \swtSlice, allocate.(), 0, group,
                        \out, bus, \sendBus, bus + 10, \buf, buffers[event[\sample]],
                        \position, event[\position] + (elapsed * rate),
                        \rate, rate, \hold, hold, \amp, amp, \pan, pan,
                        \wet, event[\wet] ? 0.30];
                } {
                    var instrument = (kick: \swhCircuitKick, snare: \swhCircuitSnare,
                        hat: \swhCircuitHat, ghost: \swhCircuitGhost)[kind];
                    if(instrument.isNil) { Error("Unknown song event kind " ++ kind).throw };
                    message = [\s_new, instrument, allocate.(), 0, group,
                        \out, bus + 4, \roomBus, bus + 10,
                        \amp, amp, \hold, hold, \pan, pan,
                        \rate, event[\rate] ? 1, \send, event[\wet] ? 0.12];
                } }
            );
            append.(time, message);
        };
    };
    append.(finish - 12, [\n_set, ids[\bass], \amp, 0]);
    append.(finish - 11, [\n_set, ids[\master], \gate, 0]);
    append.(finish - 0.6, [\n_free, group]);
    if(bufferIDs.isNil) { buffers.do { |buf| append.(finish - 0.3, [\b_free, buf]) } };
    append.(finish, [0]);
    performance = Score.new; performance.score = rows.asArray; performance.sort;
    performance
};
~swiMakeScore = makeScore;

// Live playback owns exactly one group and six buffers, including interrupted loads.
~swiPlay = { |first = 0, bars = 160|
    var owned = s, buffers = [], bus, group, performance, loading, stop, emergency;
    var stopped = false, freed = false, started = 0, resource, finalize, scheduleCleanup;
    var previousResource = ~swiResources;
    // Validate before stopping an existing performance.
    if(first != first.asInteger or: {bars != bars.asInteger or: {
        first < 0 or: {bars < 1 or: {(first + bars) > 160}}
    }}) { Error("Choose whole bars within 1..160").throw };
    if(owned.serverRunning and: {owned.options.memSize < 65536}) {
        Error("The remix needs 65536 KB audio memory. Set s.options.memSize = 65536 and restart the server.").throw
    };
    if(owned.serverRunning.not) { owned.options.memSize = owned.options.memSize.max(65536) };
    ~swiStop.tryPerform(\value); ~swiLoading.tryPerform(\stop);
    ~swiReady = false; ~swiLastError = nil;
    finalize = {
        if(freed.not) {
            freed = true; buffers.do(_.free); if(bus.notNil) { bus.free };
            if(~swiResources === resource) { ~swiResources = nil };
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
            if(~swiStop === stop) { ~swiStop = nil; ~swiReady = false };
            if(loading !== thisThread) { loading.tryPerform(\stop) };
        };
        scheduleCleanup.();
    };
    emergency = { stop.value(true) };
    CmdPeriod.add(emergency); ~swiStop = stop;
    loading = Routine({
        var deadline;
        try {
            deadline = Main.elapsedTime + 3;
            while {previousResource.notNil and: {~swiResources === previousResource and: {
                Main.elapsedTime < deadline
            }}} { 0.01.wait };
            owned.bootSync;
            if(stopped.not) {
                definitions.do { |def| owned.sendMsg(\d_recv, def.asBytes) }; owned.sync;
                if(stopped.not) {
                    bus = Bus.audio(owned, 16); group = Group.head(owned.defaultGroup);
                    buffers = files.collect { |path| Buffer.read(owned, path) };
                    resource = (server: owned, bus: bus, group: group, buffers: buffers);
                    ~swiResources = resource; group.onFree { stop.value(true) };
                    owned.sync;
                    if(stopped.not) {
                        performance = makeScore.(first, bars, bus.index, group.nodeID, false,
                            { owned.nextNodeID }, buffers.collect(_.bufnum));
                        started = Main.elapsedTime; performance.play(owned, SystemClock);
                        ~swiReady = true;
                        ["SWI_PLAYING", first + 1, bars, performance.endTime].postln;
                    };
                };
            };
        } { |error| ~swiLastError = error; stop.value; error.reportError };
    });
    ~swiLoading = loading; loading.play(AppClock);
};

if(setupOnly.not) {
    if(output.notNil) {
        var score = makeScore.(start, count);
        score.write(output, TempoClock.new(1));
        ["SWI_EXPORTED", start + 1, count, score.endTime, ~swiAllEvents.size].postln;
        0.exit;
    } { ~swiPlay.(start, count) };
};
)
