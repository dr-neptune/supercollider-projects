// Scoped native playback for the selected Lattice Bloom arrangement.
// The entry point supplies sections, definitions, sample paths and makeScore.
// Loading this file installs functions only; it never starts or quits a server.
(
var definitions=~lbBloomDefinitions.copy,files=~lbBloomFiles.copy,makeScore=~lbBloomMakeScore;
var totalBars=~lbBloomSections.last[\last];
~lbBloomReady=~lbBloomReady ? false;
~lbBloomStop=~lbBloomStop ?? {{}};
~lbBloomPlay={ |first=0,count=(totalBars)|
    var owned=s ? Server.default,bus,group,buffers=[],performance,loading,cleanup;
    var stopped=false,freed=false,groupEnded=false,started=0,resource,stop,emergency;
    var finalize,scheduleCleanup,previousResource=~lbBloomResources;
    // Validate before stopping a useful existing take or changing its globals.
    if(first.isInteger.not or: {count.isInteger.not}) {Error("Choose integer bar indices and counts").throw};
    if(first<0 or: {first>=totalBars or: {count<=0}}) {
        Error("Choose Bloom bars within 1.."++totalBars).throw
    };
    count=count.min(totalBars-first);
    if(makeScore.isKindOf(Function).not or: {definitions.isNil or: {definitions.isEmpty}}) {
        Error("Load the complete Bloom score before playback").throw
    };
    if(files.isNil or: {files.isEmpty}) {Error("Bloom source files are missing").throw};
    files.do { |path| if(File.exists(path).not) {Error("Missing Bloom source: "++path).throw} };
    if(owned.serverRunning) {
        if(owned.options.memSize<65536 or: {owned.options.numWireBufs<1024}) {
            Error("Bloom needs 65536 KB audio memory and 1024 wire buffers; restart with C-c r").throw
        };
    } {
        owned.options.memSize=owned.options.memSize.max(65536);
        owned.options.numWireBufs=owned.options.numWireBufs.max(1024);
    };
    ~lbBloomStop.tryPerform(\value);
    ~lbBloomReady=false;~lbBloomLastError=nil;
    resource=(server:owned,bus:nil,group:nil,buffers:buffers,phase:\loading);
    ~lbBloomResources=resource;
    finalize={
        if(freed.not) {
            freed=true;
            buffers.do { |buffer|
                var message=buffer.freeMsg;
                if(owned.serverRunning and: {message.notNil}) {owned.listSendMsg(message)};
            };
            if(bus.notNil) {bus.free};
            if(group.notNil) {group.unregister};
            resource[\phase]=\freed;
            if(~lbBloomResources===resource) {~lbBloomResources=nil};
            CmdPeriod.remove(emergency);
        };
    };
    scheduleCleanup={
        if(freed.not) {
            cleanup.tryPerform(\stop);
            cleanup=Routine({
                // Drain only this take's timestamped work before recycling its
                // buffer IDs and bus. Reads already accepted by the server may
                // still finish after the loading Routine has been cancelled.
                (owned.latency+0.12).wait;
                if(owned.serverRunning) {owned.sync};
                finalize.();
            }).play(SystemClock);
        };
    };
    stop={ |natural=false|
        if(stopped.not) {
            stopped=true;resource[\phase]=\stopping;
            if(performance.notNil and: {(Main.elapsedTime-started)<performance.endTime}) {performance.stop};
            if(group.notNil and: {natural.not and: {groupEnded.not and: {owned.serverRunning}}}) {
                owned.sendBundle(owned.latency+0.03,[\n_free,group.nodeID]);
            };
            if(~lbBloomStop===stop) {~lbBloomReady=false};
            if(~lbBloomLoading===loading) {~lbBloomLoading=nil};
            if(loading!==thisThread) {loading.tryPerform(\stop)};
        };
        // CmdPeriod clears clocks before calling handlers. Repeated stop must
        // recreate the cleanup Routine even if an earlier stop already ran.
        scheduleCleanup.();
    };
    emergency={
        // CmdPeriod normally frees server nodes itself. If that behavior was
        // disabled by the caller, explicitly free only this player's group.
        stop.value(CmdPeriod.freeServers);
    };
    CmdPeriod.add(emergency);~lbBloomStop=stop;
    loading=Routine({
        var memory,deadline;
        try {
            deadline=Main.elapsedTime+5;
            // A new identity is already published; use the old resource's own
            // phase so concurrent replacement cannot hide unfinished cleanup.
            while {previousResource.notNil and: {previousResource[\phase]!=\freed and: {
                Main.elapsedTime<deadline}}} {0.01.wait};
            if(previousResource.notNil and: {previousResource[\phase]!=\freed}) {
                Error("Previous Bloom take did not finish releasing its resources").throw
            };
            owned.bootSync;
            owned.rtMemoryStatus { |free,largest| memory=[free,largest] };
            deadline=Main.elapsedTime+3;
            while {memory.isNil and: {Main.elapsedTime<deadline}} {0.01.wait};
            // Inspect the running pool too: changing ServerOptions cannot grow
            // memory after a server has already booted.
            if(memory.isNil or: {memory[0]<(48*1024*1024) or: {memory[1]<(32*1024*1024)}}) {
                Error("Insufficient free audio memory for Bloom's long space; restart with C-c r").throw
            };
            if(stopped.not) {
                definitions.do { |definition| owned.sendMsg(\d_recv,definition.asBytes) };owned.sync;
                if(stopped.not) {
                    bus=Bus.audio(owned,16);group=Group.head(owned.defaultGroup);
                    group.onFree {
                        var era=CmdPeriod.era;
                        // NodeWatcher.clear synthesizes n_end during CmdPeriod,
                        // including when freeServers=false. Defer until its era
                        // advances so that only an actual node end is natural.
                        SystemClock.sched(0,{
                            if(CmdPeriod.era==era) {groupEnded=true;stop.value(true)};
                            nil
                        });
                    };
                    buffers=files.collect { |path| Buffer.read(owned,path) };
                    resource[\bus]=bus;resource[\group]=group;resource[\buffers]=buffers;
                    owned.sync;
                    if(stopped.not) {
                        if(buffers.any { |buffer| buffer.numFrames.isNil or: {buffer.numFrames<=0} }) {
                            Error("A Bloom source buffer failed to load").throw
                        };
                        performance=makeScore.(first,count,bus.index,group.nodeID,false,
                            {owned.nextNodeID},buffers.collect(_.bufnum));
                        resource[\score]=performance;resource[\phase]=\playing;
                        started=Main.elapsedTime;performance.play(owned,SystemClock);
                        ~lbBloomReady=true;
                        ["LB_BLOOM_PLAYING",first+1,count,performance.endTime].postln;
                    };
                };
            };
        } { |error|
            if(~lbBloomStop===stop) {~lbBloomLastError=error};
            stop.value;["LB_BLOOM_LOAD_FAILED",error.what].postln;
        };
    });
    ~lbBloomLoading=loading;loading.play(AppClock);
};
)
