// Same Way Home — Cloud remix. Evaluate this saved entry to play all 128 bars.
// SWF_SCORE_OSC exports the performance, SWF_START_BAR / SWF_BARS select one-based passages.
(
var directory = thisProcess.nowExecutingPath.dirname;
var definitions, files, makeScore, beatSeconds;
var priorSetup = ~swrSetupOnly;
var output = "SWF_SCORE_OSC".getenv, setupOnly = ~swfSetupOnly ? false;
var start = ("SWF_START_BAR".getenv ? "1").asInteger - 1;
var count = ("SWF_BARS".getenv ? "128").asInteger;

~swrSetupOnly = true;
{ (directory.dirname +/+ "long-way-remix/score.scd").load }.protect {~swrSetupOnly = priorSetup};
~swfBpm = ~swrBpm; ~swfBars = ~swrBars;
files = ~swrFiles.copy;
// Preserve the original index-derived drum colour before replacing melodic events.
~swfSourceEvents = ~swrAllEvents.collect { |event, index|
    var result = event.copy;
    if([\kick, \snare, \hat, \ghost, \zap].includes(event[\kind])) {
        result[\shade] = 1 + ([0, -0.012, 0.009, -0.005].wrapAt(index));
    };
    result
};
(directory +/+ "form.scd").load;
(directory +/+ "voices.scd").load;
definitions = ~swrAllDefinitions ++ ~swfDefinitions;
beatSeconds = 60 / ~swfBpm;

~swfAllEvents = ~swfEvents;
~swfFiles = files;
~swfAllDefinitions = definitions;

makeScore = { |first = 0, bars = 128, bus = 16, group = 1000,
    createGroup = true, nextID, bufferIDs|
    var rows = List.new, serial = 10000, allocate, append, buffers;
    var begin, end, finish, section, ids = (), performance, bassStarts;
    if(first != first.asInteger or: {bars != bars.asInteger or: {
        first < 0 or: {bars < 1 or: {(first + bars) > ~swfBars}}
    }}) { Error("Choose whole bars within 1..128").throw };
    begin = first * 4; end = (first + bars) * 4;
    bassStarts = ~swfAllEvents.select { |event| event[\kind] == \bass }.collect { |event| event[\beat] };
    finish = 0.12 + ((end - begin) * beatSeconds) + 12;
    allocate = nextID ?? { { serial = serial + 1; serial } };
    append = { |time, message| rows.add([time, message]) };
    buffers = bufferIDs ? Array.series(files.size, 0, 1);
    if(buffers.size != files.size) { Error("Five remix buffers are required").throw };
    [\bass, \drums, \tone, \voice, \pad, \master].do { |name| ids[name] = allocate.() };
    definitions.do { |def| append.(0, [\d_recv, def.asBytes]) };
    if(bufferIDs.isNil) { files.do { |path, i| append.(0, [\b_allocRead, buffers[i], path]) } };
    if(createGroup) { append.(0.02, [\g_new, group, 0, 0]) };
    section = ~swfSections.detect { |s| first >= s[\first] and: {first < s[\last]} };
    [
        [\s_new, \swfBass, ids[\bass], 1, group, \out, bus, \amp, 0],
        [\s_new, \swrDrumSpace, ids[\drums], 1, group,
            \in, bus + 4, \sendIn, bus + 6, \out, bus],
        [\s_new, \swrPadBus, ids[\pad], 1, group,
            \in, bus + 12, \out, bus, \level, section[\padLevel]],
        [\s_new, \swfSpace, ids[\tone], 1, group,
            \in, bus + 2, \sidechain, bus, \out, bus,
            \wet, section[\wet], \echo, section[\echo], \width, section[\width]],
        [\s_new, \swrVocalSpace, ids[\voice], 1, group, \in, bus + 8, \out, bus, \wet, 0.72],
        [\s_new, \swrMaster, ids[\master], 1, group, \in, bus, \out, 0, \gain, 2.836737142, \release, 10]
    ].do { |message| append.(0.04, message) };
    ~swfSections.do { |s|
        var at = s[\first] * 4;
        if(at >= begin and: {at < end}) {
            var time = 0.12 + ((at - begin) * beatSeconds);
            append.(time, [\n_set, ids[\tone], \wet, s[\wet], \echo, s[\echo], \width, s[\width]]);
            append.(time, [\n_set, ids[\pad], \level, s[\padLevel]]);
        };
    };
    ~swfAllEvents.do { |event|
        var at = event[\beat], kind = event[\kind], hold = event[\duration] * beatSeconds;
        var elapsed = 0, selected = at >= begin and: {at < end}, time, message;
        var amp = event[\amp], pan = event[\pan] ? 0;
        if([\pad, \vocal, \grain, \bass].includes(kind) and: {at < begin}) {
            selected = (at + event[\duration]) > begin;
            elapsed = (begin - at) * beatSeconds;
        };
        if(selected) {
            time = 0.12 + ((at - begin).max(0) * beatSeconds);
            hold = (hold - elapsed).max(0.02);
            switch(kind,
                \lead, {
                    message = [\s_new, \swfLead, allocate.(), 0, group, \out, bus, \sendBus, bus + 2,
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
                    var noteEnd = (at + event[\duration]).min(end);
                    var connects = bassStarts.any { |beat| (beat - noteEnd).abs < 0.000001 };
                    message = [\n_set, ids[\bass], \freq, event[\pitch].midicps,
                        \amp, amp, \velocity, 1, \level, 1, \t_hit, 1];
                    if(connects.not and: {noteEnd < end}) {
                        append.(0.12 + ((noteEnd - begin) * beatSeconds),
                            [\n_set, ids[\bass], \amp, 0]);
                    };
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
                        \shade, event[\shade] ? 1,
                        \soft, if(kind == \ghost, 1, 0)];
                }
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
~swfMakeScore = makeScore;

// Live playback owns exactly one group and five buffers, including interrupted loads.
~swfPlay = { |first = 0, bars = 128|
    var owned = s, buffers = [], bus, group, performance, loading, stop, emergency;
    var stopped = false, freed = false, started = 0, resource, finalize, scheduleCleanup;
    var previousResource = ~swfResources;
    // Validate before stopping an existing performance.
    if(first != first.asInteger or: {bars != bars.asInteger or: {
        first < 0 or: {bars < 1 or: {(first + bars) > 128}}
    }}) { Error("Choose whole bars within 1..128").throw };
    if(owned.serverRunning and: {owned.options.memSize < 65536}) {
        Error("The remix needs 65536 KB audio memory. Set s.options.memSize = 65536 and restart the server.").throw
    };
    if(owned.serverRunning.not) { owned.options.memSize = owned.options.memSize.max(65536) };
    ~swfStop.tryPerform(\value); ~swfLoading.tryPerform(\stop);
    ~swfReady = false; ~swfLastError = nil;
    finalize = {
        if(freed.not) {
            freed = true; buffers.do(_.free); if(bus.notNil) { bus.free };
            if(~swfResources === resource) { ~swfResources = nil };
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
            if(~swfStop === stop) { ~swfStop = nil; ~swfReady = false };
            if(loading !== thisThread) { loading.tryPerform(\stop) };
        };
        scheduleCleanup.();
    };
    emergency = { stop.value(true) };
    CmdPeriod.add(emergency); ~swfStop = stop;
    loading = Routine({
        var deadline;
        try {
            deadline = Main.elapsedTime + 3;
            while {previousResource.notNil and: {~swfResources === previousResource and: {
                Main.elapsedTime < deadline
            }}} { 0.01.wait };
            owned.bootSync;
            if(stopped.not) {
                definitions.do { |def| owned.sendMsg(\d_recv, def.asBytes) }; owned.sync;
                if(stopped.not) {
                    bus = Bus.audio(owned, 16); group = Group.head(owned.defaultGroup);
                    buffers = files.collect { |path| Buffer.read(owned, path) };
                    resource = (server: owned, bus: bus, group: group, buffers: buffers);
                    ~swfResources = resource; group.onFree { stop.value(true) };
                    owned.sync;
                    if(stopped.not) {
                        performance = makeScore.(first, bars, bus.index, group.nodeID, false,
                            { owned.nextNodeID }, buffers.collect(_.bufnum));
                        started = Main.elapsedTime; performance.play(owned, SystemClock);
                        ~swfReady = true;
                        ["SWF_PLAYING", first + 1, bars, performance.endTime].postln;
                    };
                };
            };
        } { |error| ~swfLastError = error; stop.value; error.reportError };
    });
    ~swfLoading = loading; loading.play(AppClock);
};

if(setupOnly.not) {
    if(output.notNil) {
        var score = makeScore.(start, count);
        score.write(output, TempoClock.new(1));
        ["SWF_EXPORTED", start + 1, count, score.endTime, ~swfAllEvents.size].postln;
        0.exit;
    } { ~swfPlay.(start, count) };
};
)
