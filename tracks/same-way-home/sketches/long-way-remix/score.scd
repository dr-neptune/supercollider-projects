// Same Way Home — Long Way remix. Evaluate this saved file to play.
// SWR_SCORE_OSC exports the same performance for offline rendering.
// SWR_START_BAR and SWR_BAR_COUNT select a passage, using one-based bars.
(
var directory = thisProcess.nowExecutingPath.dirname;
var track = directory.dirname.dirname, root = track.dirname.dirname;
var definitions, files, makeScore, extra, beatSeconds;
var output = "SWR_SCORE_OSC".getenv, setupOnly = ~swrSetupOnly ? false;
var start = ("SWR_START_BAR".getenv ? "1").asInteger - 1;
var count = ("SWR_BAR_COUNT".getenv ? "128").asInteger;

(directory +/+ "voices.scd").load;
(directory +/+ "form.scd").load;
(root +/+ "instruments/round-bass.scd").load;
(root +/+ "instruments/synthetic-drums.scd").load;
definitions = ~swrDefinitions ++ [\swhRoundBass, \swhCircuitKick, \swhCircuitSnare,
    \swhCircuitHat, \swhCircuitGhost, \swhCircuitZap].collect { |name|
    SynthDescLib.global.at(name).def
};
definitions = definitions.add(SynthDef(\swrPadBus, { |in, out, level = 1|
    Out.ar(out, In.ar(in, 2) * Lag.kr(level, 1.2));
}));
files = ["same-way-home-diffsinger.wav", "same-way-home-lamp-answer.wav",
    "same-way-home-swell-return.wav", "same-way-home-door-echo.wav",
    "tape/global-piano-d5.wav"].collect { |name| track +/+ "samples" +/+ name };
files.do { |path| if(File.exists(path).not) { Error("Missing remix source " ++ path).throw } };
beatSeconds = 60 / ~swrBpm;

// Whole sung performances retain their original pickups and concert pitch.
extra = [
    (kind: \vocal, beat: 44, duration: 36, sample: 0, amp: 0.60, pan: 0),
    (kind: \vocal, beat: 126, duration: 17, sample: 1, amp: 0.62, pan: 0),
    (kind: \vocal, beat: 384, duration: 21.5, sample: 2, amp: 0.64, pan: 0),
    (kind: \vocal, beat: 486, duration: 9.5, sample: 3, amp: 0.53, pan: 0),
    (kind: \vocal, beat: 29.5, duration: 1.8, sample: 0, position: 6.6,
        rate: -1, amp: 0.30, pan: -0.2),
    (kind: \vocal, beat: 350.5, duration: 1.3, sample: 0, position: 6.5,
        rate: -1, amp: 0.26, pan: 0.2)
];
// The sustained vowel in "time" becomes pitched breath in the new middle.
[[258, 57, 8], [274, 60, 6], [290, 64, 7], [306, 62, 8]].do { |row, i|
    extra = extra.add((kind: \grain, beat: row[0], pitch: row[1], duration: row[2],
        sample: 0, position: 6.15, sourceMidi: 62, amp: 0.18,
        pan: [-0.25, 0.20, -0.12, 0.12][i], seed: 6140 + i));
};
// Tiny answers are restricted to two transitions, leaving sung phrases intact.
[[98.75, 62], [102.5, 69], [106.75, 64], [111.5, 62],
    [338.5, 69], [341.5, 64], [345, 62]].do { |row, i|
    extra = extra.add((kind: \grain, beat: row[0], pitch: row[1], duration: 0.65,
        sample: 0, position: 6.15, sourceMidi: 62, amp: 0.20,
        pan: [-0.4, 0.35].wrapAt(i), seed: 6300 + i));
};
~swrAllEvents = (~swrEvents ++ extra).sort { |a, b| a[\beat] < b[\beat] };
~swrFiles = files;
~swrAllDefinitions = definitions;

makeScore = { |first = 0, bars = 128, bus = 16, group = 1000,
    createGroup = true, nextID, bufferIDs|
    var rows = List.new, serial = 10000, allocate, append, buffers;
    var begin, end, finish, section, ids = (), performance;
    if(first != first.asInteger or: {bars != bars.asInteger or: {
        first < 0 or: {bars < 1 or: {(first + bars) > ~swrBars}}
    }}) { Error("Choose whole bars within 1..128").throw };
    begin = first * 4; end = (first + bars) * 4;
    finish = 0.12 + ((end - begin) * beatSeconds) + 12;
    allocate = nextID ?? { { serial = serial + 1; serial } };
    append = { |time, message| rows.add([time, message]) };
    buffers = bufferIDs ? Array.series(files.size, 0, 1);
    if(buffers.size != files.size) { Error("Five remix buffers are required").throw };
    [\bass, \drums, \tone, \voice, \pad, \master].do { |name| ids[name] = allocate.() };
    definitions.do { |def| append.(0, [\d_recv, def.asBytes]) };
    if(bufferIDs.isNil) { files.do { |path, i| append.(0, [\b_allocRead, buffers[i], path]) } };
    if(createGroup) { append.(0.02, [\g_new, group, 0, 0]) };
    section = ~swrSections.detect { |s| first >= s[\first] and: {first < s[\last]} };
    [
        [\s_new, \swhRoundBass, ids[\bass], 1, group, \out, bus, \amp, 0.28],
        [\s_new, \swrDrumSpace, ids[\drums], 1, group,
            \in, bus + 4, \sendIn, bus + 6, \out, bus],
        [\s_new, \swrPadBus, ids[\pad], 1, group,
            \in, bus + 12, \out, bus, \level, section[\padLevel]],
        [\s_new, \swrToneSpace, ids[\tone], 1, group,
            \in, bus + 2, \sidechain, bus, \out, bus,
            \wet, section[\wet], \echo, section[\echo], \width, section[\width]],
        [\s_new, \swrVocalSpace, ids[\voice], 1, group, \in, bus + 8, \out, bus, \wet, 0.72],
        [\s_new, \swrMaster, ids[\master], 1, group, \in, bus, \out, 0, \gain, 3.45, \release, 10]
    ].do { |message| append.(0.04, message) };
    ~swrSections.do { |s|
        var at = s[\first] * 4;
        if(at >= begin and: {at < end}) {
            var time = 0.12 + ((at - begin) * beatSeconds);
            append.(time, [\n_set, ids[\tone], \wet, s[\wet], \echo, s[\echo], \width, s[\width]]);
            append.(time, [\n_set, ids[\pad], \level, s[\padLevel]]);
        };
    };
    ~swrAllEvents.do { |event, index|
        var at = event[\beat], kind = event[\kind], hold = event[\duration] * beatSeconds;
        var elapsed = 0, selected = at >= begin and: {at < end}, time, message;
        var amp = event[\amp], pan = event[\pan] ? 0;
        if([\pad, \vocal, \grain].includes(kind) and: {at < begin}) {
            selected = (at + event[\duration]) > begin;
            elapsed = (begin - at) * beatSeconds;
        };
        if(selected) {
            time = 0.12 + ((at - begin).max(0) * beatSeconds);
            hold = (hold - elapsed).max(0.02);
            switch(kind,
                \lead, {
                    message = [\s_new, \swrLead, allocate.(), 0, group, \out, bus, \sendBus, bus + 2,
                        \freq, event[\pitch].midicps, \hold, hold, \amp, amp, \pan, pan,
                        \color, event[\color] ? 0, \wet, event[\wet] ? 0.18,
                        \cutoff, event[\cutoff] ? 6500, \release, event[\release] ? 0.65,
                        \attack, event[\attack] ? 0.008];
                },
                \piano, {
                    message = [\s_new, \swrPiano, allocate.(), 0, group, \out, bus, \sendBus, bus + 2,
                        \buf, buffers[4], \freq, event[\pitch].midicps, \hold, hold,
                        \amp, amp * 1.35, \pan, pan, \wet, event[\wet] ? 0.18];
                },
                \pad, {
                    var attack = event[\attack] ? 0.9;
                    message = [\s_new, \swrPad, allocate.(), 0, group, \out, bus + 12,
                        \freq, event[\pitch].midicps, \hold, (hold - attack).max(0.01), \amp, amp * 1.2, \pan, pan,
                        \attack, attack, \release, event[\release] ? 3];
                },
                \bass, {
                    message = [\n_set, ids[\bass], \freq, event[\pitch].midicps,
                        \amp, amp, \velocity, 1, \level, 1, \t_hit, 1];
                },
                \vocal, {
                    var rate = event[\rate] ? 1;
                    message = [\s_new, \swrVocal, allocate.(), 0, group, \out, bus + 8,
                        \buf, buffers[event[\sample]], \position, (event[\position] ? 0) + (elapsed * rate),
                        \rate, rate, \hold, hold, \amp, amp, \pan, pan];
                },
                \grain, {
                    message = [\s_new, \swrGrain, allocate.(), 0, group, \out, bus + 8,
                        \buf, buffers[event[\sample]], \position, event[\position],
                        \sourceMidi, event[\sourceMidi], \freq, event[\pitch].midicps,
                        \hold, hold, \amp, amp, \pan, pan, \seed, event[\seed]];
                },
                {
                    var instrument = (kick: \swhCircuitKick, snare: \swhCircuitSnare,
                        hat: \swhCircuitHat, ghost: \swhCircuitGhost, zap: \swhCircuitZap)[kind];
                    if(instrument.isNil) { Error("Unknown remix event kind " ++ kind).throw };
                    message = [\s_new, instrument, allocate.(), 0, group,
                        \out, bus + 4, \roomBus, bus + 6, \amp, amp, \pan, pan,
                        \hold, hold, \send, event[\wet] ? 0.10, \rate, event[\rate] ? 1,
                        \shade, 1 + ([0, -0.012, 0.009, -0.005].wrapAt(index)),
                        \soft, if(kind == \ghost, 1, 0)];
                }
            );
            append.(time, message);
        };
    };
    append.(finish - 11, [\n_set, ids[\master], \gate, 0]);
    append.(finish - 0.6, [\n_free, group]);
    if(bufferIDs.isNil) { buffers.do { |buf| append.(finish - 0.3, [\b_free, buf]) } };
    append.(finish, [0]);
    performance = Score.new; performance.score = rows.asArray; performance.sort;
    performance
};
~swrMakeScore = makeScore;

// Live playback owns exactly one group and five buffers, including interrupted loads.
~swrPlay = { |first = 0, bars = 128|
    var owned = s, buffers = [], bus, group, performance, loading, stop, emergency;
    var stopped = false, freed = false, started = 0, resource, finalize, scheduleCleanup;
    var previousResource = ~swrResources;
    // Validate before stopping an existing performance.
    if(first != first.asInteger or: {bars != bars.asInteger or: {
        first < 0 or: {bars < 1 or: {(first + bars) > 128}}
    }}) { Error("Choose whole bars within 1..128").throw };
    if(owned.serverRunning and: {owned.options.memSize < 65536}) {
        Error("The remix needs 65536 KB audio memory. Set s.options.memSize = 65536 and restart the server.").throw
    };
    if(owned.serverRunning.not) { owned.options.memSize = owned.options.memSize.max(65536) };
    ~swrStop.tryPerform(\value); ~swrLoading.tryPerform(\stop);
    ~swrReady = false; ~swrLastError = nil;
    finalize = {
        if(freed.not) {
            freed = true; buffers.do(_.free); if(bus.notNil) { bus.free };
            if(~swrResources === resource) { ~swrResources = nil };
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
            if(~swrStop === stop) { ~swrStop = nil; ~swrReady = false };
            if(loading !== thisThread) { loading.tryPerform(\stop) };
        };
        scheduleCleanup.();
    };
    emergency = { stop.value(true) };
    CmdPeriod.add(emergency); ~swrStop = stop;
    loading = Routine({
        var deadline;
        try {
            deadline = Main.elapsedTime + 3;
            while {previousResource.notNil and: {~swrResources === previousResource and: {
                Main.elapsedTime < deadline
            }}} { 0.01.wait };
            owned.bootSync;
            if(stopped.not) {
                definitions.do { |def| owned.sendMsg(\d_recv, def.asBytes) }; owned.sync;
                if(stopped.not) {
                    bus = Bus.audio(owned, 16); group = Group.head(owned.defaultGroup);
                    buffers = files.collect { |path| Buffer.read(owned, path) };
                    resource = (server: owned, bus: bus, group: group, buffers: buffers);
                    ~swrResources = resource; group.onFree { stop.value(true) };
                    owned.sync;
                    if(stopped.not) {
                        performance = makeScore.(first, bars, bus.index, group.nodeID, false,
                            { owned.nextNodeID }, buffers.collect(_.bufnum));
                        started = Main.elapsedTime; performance.play(owned, SystemClock);
                        ~swrReady = true;
                        ["SWR_PLAYING", first + 1, bars, performance.endTime].postln;
                    };
                };
            };
        } { |error| ~swrLastError = error; stop.value; error.reportError };
    });
    ~swrLoading = loading; loading.play(AppClock);
};

if(setupOnly.not) {
    if(output.notNil) {
        var score = makeScore.(start, count);
        score.write(output, TempoClock.new(1));
        ["SWR_EXPORTED", start + 1, count, score.endTime, ~swrAllEvents.size].postln;
        0.exit;
    } { ~swrPlay.(start, count) };
};
)
