// Lattice Bloom — generative IDM. Orca is the only musical clock.
// ./bin/orca-track launches both applications with separate ports.
// Project startup adds absolute frame/tempo to Orca's clock packets.
// C-c C-s / CmdPeriod stops this receiver when evaluated in Emacs.
// Offline: LB_TRACE=/absolute/trace.tsv LB_SCORE_OSC=/tmp/lb.osc ./bin/sclang -D this-file
(
var directory=thisProcess.nowExecutingPath.dirname.dirname;
var oscPath="LB_SCORE_OSC".getenv, tracePath="LB_TRACE".getenv;
var firstBar=("LB_START_BAR".getenv ? "1").asInteger-1;
var bars=("LB_BAR_COUNT".getenv ? "64").asInteger;
var bpm=("LB_BPM".getenv ? "116").asFloat;
var beatSeconds=60/bpm, tail=6.1;
var port=("LB_OSC_PORT".getenv ? "57130").asInteger;
var serverPort="LB_SERVER_PORT".getenv;
var controlPort=("LB_ORCA_PORT".getenv ? "49160").asInteger;
var server, makeSetup, makeScore, generation;

if(firstBar<0 or: {firstBar>=64} or: {bars<1}) { Error("Invalid Lattice Bloom passage").throw };
bars=bars.min(64-firstBar);
~lbGeneration=(~lbGeneration ? 0)+1;
generation=~lbGeneration;
~lbLoading.stop;
~lbStop.value(true);
("LB_ENGINE_PATH".getenv ? (directory +/+ "parts/engine.scd")).load;

makeSetup={ |bus,group,ids|
    [
        [\s_new,\swhRoundBass,ids.bass,1,group,\out,bus,\amp,0.31,\decay,0.76],
        [\s_new,\lbToneChannel,ids.lead,1,group,\in,bus+4,\out,bus,\pan,-0.13,\gain,0.88],
        [\s_new,\lbToneChannel,ids.glint,1,group,\in,bus+6,\out,bus,\pan,0.34,\gain,0.37,\send,0.6],
        [\s_new,\lbSpace,ids.space,1,group,\in,bus,\beat,beatSeconds]
    ]
};

makeScore={
    var rows=List.new, serial=1100, ids=(bass:1001,lead:1002,glint:1003,space:1004);
    var bus=16, group=1000, start=firstBar*16, finish=(firstBar+bars)*16;
    var duration=bars*16*beatSeconds/4, score;
    var append={|time,message| rows.add([time,message])};
    var allocate={serial=serial+1;serial};
    ~lbDefinitions.do { |def| append.(0,[\d_recv,def.asBytes]) };
    append.(0.02,[\g_new,group,0,0]);
    makeSetup.(bus,group,ids).do { |msg| append.(0.04,msg) };
    File.readAllString(tracePath).split(Char.nl).do { |line|
        if(line.size>0) {
            var fields=line.split(Char.tab), frame=fields[0].asInteger;
            if(frame>=start and: {frame<finish}) {
                ~lbCommands.(fields[1],fields.copyRange(2,fields.size-1).collect(_.asInteger),
                    frame,bus,group,ids,allocate,beatSeconds).do { |entry|
                    append.(0.1+((frame-start)*beatSeconds/4)+entry[0],entry[1]);
                };
            };
        };
    };
    append.(0.1+duration,[\n_set,ids.bass,\amp,0]);
    append.(0.1+duration,[\n_set,ids.space,\gate,0]);
    append.(0.1+duration+tail,[\n_free,group]);
    append.(0.12+duration+tail,[0]);
    score=Score.new;
    score.score=rows.asArray;
    score.sort;
    score
};

if(oscPath.notNil) {
    var score;
    if(tracePath.isNil) { Error("LB_TRACE must identify the compiled Orca TSV").throw };
    score=makeScore.value;
    score.write(oscPath,TempoClock.new(1));
    ["LB_EXPORTED",oscPath,firstBar+1,bars,score.endTime].postln;
    0.exit;
} {
    if("LB_SETUP_ONLY".getenv != "1") {
        server=if(serverPort.notNil) {
            Server(\latticeBloom,NetAddr("127.0.0.1",serverPort.asInteger))
        } { s };
        ~lbServer=server;
        if(serverPort.notNil) {
            server.options.numInputBusChannels=0;
            server.options.numOutputBusChannels=2;
        };
        server.latency=0.2;
        ~lbLoading=Routine({
            var group,bus,ids,listeners=List.new,active=true,cleaned=false;
            var stop,cleanup,emergency,releaseRoutine,cleanupRoutine,prepared=false,serverCleared=false;
            var frame=firstBar*16,measuredBeat=beatSeconds,gotClock=false,packets=0;
            var endFrame=(firstBar+bars)*16;
            var control=NetAddr("127.0.0.1",controlPort);
            var allocate={server.nextNodeID};
            var allowed=['/t','/k','/s','/b','/h','/m','/x','/c','/a'];
            var audit=if("LB_AUDIT_PATH".getenv.notNil) {File("LB_AUDIT_PATH".getenv,"w")};
            ~lbReady=false;
            // Install before boot or any sync can suspend loading. Emergency
            // cleanup remains registered until the server confirms completion.
            cleanup={
                cleanupRoutine.stop;
                cleanupRoutine=Routine({
                    // Keep the old group until timestamped notes/ornaments
                    // queued before a manual reload have reached the server.
                    (server.latency+0.4).wait;
                    if(server.serverRunning) {server.sync};
                    if(cleaned.not) {
                        cleaned=true;
                        // NodeWatcher flags can lag startup/reset notifications.
                        // Ownership, rather than isPlaying, decides teardown.
                        if(group.notNil and: {serverCleared.not}) {group.free};
                        if(bus.notNil) {bus.free};
                        if(prepared and: {server.recorder.path.notNil}) {server.stopRecording};
                        if(audit.notNil) {audit.close};
                    };
                    if(server.serverRunning) {server.sync};
                    CmdPeriod.remove(emergency);
                    if(~lbStop===stop) {~lbStop=nil;~lbResources=nil;~lbReady=false};
                    ["LB_STOPPED",packets,frame].postln;
                }).play(SystemClock);
            };
            stop={ |immediate=false,natural=false|
                if(active) {
                    active=false;
                    if(generation==~lbGeneration) {~lbLoading.stop};
                    listeners.do(_.free);
                    control.sendRaw("stop".ascii.as(Int8Array));
                    if(ids.notNil and: {server.serverRunning}) {
                        server.sendBundle(if(natural,server.latency,nil),[\n_set,ids.bass,\amp,0],
                            [\n_set,ids.space,\gate,0]);
                    };
                };
                if(immediate) {
                    releaseRoutine.stop;
                    cleanup.value;
                } {
                    if(releaseRoutine.isNil and: {cleaned.not}) {
                        releaseRoutine=Routine({tail.wait;cleanup.value}).play(SystemClock);
                    };
                };
            };
            emergency={serverCleared=CmdPeriod.freeServers;stop.value(true)};
            ~lbStop=stop;
            CmdPeriod.add(emergency);
            server.bootSync;
            if(active and: {generation==~lbGeneration}) {
                ~lbDefinitions.do { |definition| definition.send(server) };
                server.sync;
                bus=Bus.audio(server,8);
                group=Group.head(server.defaultGroup).register(true);
                ~lbResources=(bus:bus.index,group:group.nodeID);
                ids=(bass:allocate.value,lead:allocate.value,glint:allocate.value,space:allocate.value);
                makeSetup.(bus.index,group.nodeID,ids).do { |msg| server.sendBundle(nil,msg) };
                server.sync;
                if("LB_RECORD_PATH".getenv.notNil) {
                    server.recHeaderFormat="wav";server.recSampleFormat="float";
                    server.prepareForRecord("LB_RECORD_PATH".getenv,2);
                    prepared=true;
                    server.sync;server.record(node:server.defaultGroup);
                    ["LB_RECORD_START",Main.elapsedTime].postln;
                };
                thisProcess.openUDPPort(port);
                listeners.add(OSCFunc({ |msg,time,address|
                    if(address.ip=="127.0.0.1") {stop.value};
                },'/lb/stop',recvPort:port));
                allowed.do { |path|
                    listeners.add(OSCFunc({ |msg,time,address|
                        var args=msg.copyRange(1,msg.size-1),valid,rawFrame;
                        valid=(address.ip=="127.0.0.1") and:
                            {args.size==2 or: {path=='/m' and: {args.size==3}}};
                        if(path=='/t') {
                            valid=valid and: {args[0].isInteger} and:
                                {args[0].inclusivelyBetween(0,9999999)} and:
                                {args[1].isNumber and: {args[1].inclusivelyBetween(60,300)}};
                        } {
                            valid=valid and:
                                {args.every {|v| v.isInteger and: {v>=0 and: {v<=35}}}};
                            if(path=='/a') {valid=valid and: {(args[0] ? 99)<=2}};
                            if(path=='/m' and: {args.size==3}) {valid=valid and: {args[2]<=2}};
                        };
                        if(valid and: {active}) {
                            if(path=='/t') {
                                rawFrame=args[0];
                                frame=rawFrame;
                                if(gotClock.not) {["LB_FIRST_FRAME",Main.elapsedTime].postln};
                                gotClock=true;
                                measuredBeat=60/args[1];
                                if(frame>=endFrame) {
                                    if("LB_LOOP".getenv=="1") {
                                        frame=(firstBar*16)+((frame-(firstBar*16)).mod(bars*16));
                                    } {
                                        stop.value(false,true);
                                    };
                                };
                                ~lbLastFrame=frame;
                                if(frame%16==0) {["LB_BAR",frame.div(16)+1,measuredBeat].postln};
                            };
                            if(active and: {gotClock}) {
                                packets=packets+1;
                                if(audit.notNil) {
                                    audit.write(([frame,path]++args++[Main.elapsedTime]).join("\t")++"\n");
                                };
                                ~lbCommands.(path,args,frame,bus.index,group.nodeID,ids,
                                    allocate,measuredBeat).do { |entry|
                                    server.sendBundle(server.latency+entry[0],entry[1]);
                                };
                            };
                        };
                    },path,recvPort:port));
                };
                ~lbReady=true;
                ["LB_READY",port,server.addr.port,controlPort,firstBar+1,bars].postln;
            };
        }).play(AppClock);
    };
};
)
