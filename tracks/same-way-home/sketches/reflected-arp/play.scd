// Emacs and the offline renderer share the same performance score.
(
var channels = ~swhReflectionBusChannels ? 16;
~swhReflectionStop = { ~swiStop.tryPerform(\value) };
~swhReflectionPlay = { |first = 0, bars = 160|
    var server = s, makeScore = ~swhReflectionScore;
    var bus, group, score, loading, resource, stop, onEmergency;
    var buffers = Dictionary.new;
    var active = false, stopped = false, previous = ~swiResources;

    if(first != first.asInteger or: { bars != bars.asInteger or: {
        first < 0 or: { bars <= 0 or: { (first + bars) > 160 } }
    } }) { Error("Choose whole bars within 1..160").throw };
    if(server.serverRunning) {
        if(server.options.memSize < 65536) {
            Error("Set s.options.memSize = 65536 and restart the server before playing this score.").throw
        }
    } { server.options.memSize = server.options.memSize.max(65536) };
    ~swiStop.tryPerform(\value);
    ~swiReady = false; ~swiLastError = nil;

    stop = { |groupAlreadyFreed = false|
        if(stopped.not) {
            stopped = true;
            if(active) { score.stop; active = false };
            if(loading !== thisThread) { loading.tryPerform(\stop) };
            if(group.notNil and: { groupAlreadyFreed.not }) {
                // Let any bundles already sent by Score.play reach the server first.
                server.sendBundle(server.latency + 0.03, [\n_free, group.nodeID]);
            };
            if(~swiStop === stop) { ~swiStop = nil; ~swiReady = false };
        };
        // CmdPeriod can clear a pending clock callback when pressed repeatedly.
        // Keep the emergency hook until a callback actually releases this run.
        SystemClock.sched(server.latency + 0.1, {
            buffers.values.do { |buffer| buffer.free }; buffers.clear;
            if(bus.notNil) { bus.free; bus = nil };
            if(~swiResources === resource) { ~swiResources = nil };
            CmdPeriod.remove(onEmergency); nil
        });
    };
    onEmergency = { stop.value(true) };
    CmdPeriod.add(onEmergency);
    ~swiStop = stop;
    loading = Routine({
        try {
            while { previous.notNil and: { ~swiResources === previous } } { 0.01.wait };
            server.bootSync;
            if(stopped.not) {
                bus = Bus.audio(server, channels);
                group = Group.head(server.defaultGroup);
                resource = (server: server, bus: bus, group: group);
                ~swiResources = resource;
                group.onFree { stop.value(true) };
                score = makeScore.(first, bars, bus.index, group.nodeID, false, { server.nextNodeID });
                // Offline scores own fixed buffer numbers. A live server can already
                // be using those numbers for other instruments or a recording.
                score.score.do { |row|
                    var cmd = row[1];
                    if(cmd[0] == \b_allocRead) {
                        buffers[cmd[1]] = Buffer.read(server, cmd[2])
                    }
                };
                score.score = score.score.reject { |row|
                    if(row[1][0] == \d_recv) {
                        server.sendMsg(*row[1]); true
                    } { [\b_allocRead, \b_free].includes(row[1][0]) }
                };
                if(buffers.notEmpty) {
                    score.score.do { |row|
                        var cmd = row[1], index;
                        if(cmd[0] == \s_new) {
                            index = cmd.indexOf(\bufnum);
                            if(index.notNil) { cmd[index + 1] = buffers.at(cmd[index + 1]).bufnum }
                        }
                    }
                };
                server.sync;
                if(stopped.not) {
                    score.play(server, SystemClock);
                    active = true; ~swiReady = true;
                    ["SWN_PLAYING", first + 1, bars, score.endTime].postln
                };
            };
        } { |error| ~swiLastError = error; stop.value; error.reportError };
    });
    ~swiLoading = loading; loading.play(AppClock)
};
)
