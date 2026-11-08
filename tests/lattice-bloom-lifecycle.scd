// Run in a dedicated interpreter/server/PipeWire runtime. Never in the music editor.
(
var root="LB_PROJECT_ROOT".getenv, score, destination, fail, waitReady, checkStopped;
var afterFirstEmergency, finalEmergency, checkLoadInterruption;
var serverFailures=0, recordingPath,ownedServer;
Server.local.stopAliveThread;
Server.local.addr=NetAddr("127.0.0.1",("LB_UNUSED_PORT".getenv).asInteger);
s=Server(\lbLifecycle,NetAddr("127.0.0.1",("LB_TEST_SERVER_PORT".getenv).asInteger));
ownedServer=s;
Server.default=s;
s.options.numInputBusChannels=0;s.options.numOutputBusChannels=2;
score=root +/+ "tracks/lattice-bloom/score.scd";
destination=NetAddr("127.0.0.1",("LB_OSC_PORT".getenv).asInteger);
recordingPath=root +/+ "tracks/lattice-bloom/renders/lattice-bloom-lifecycle-recording.wav";
OSCFunc({ |msg| serverFailures=serverFailures+1;["LB_SERVER_FAILURE",msg].postln },'/fail',s.addr);
fail={|message| ["LB_TEST_FAILED",message].postln;s.quit;1.exit};
waitReady={
    var deadline=Main.elapsedTime+10;
    while {~lbReady!=true and: {Main.elapsedTime<deadline}} {0.01.wait};
    if(~lbReady!=true) {fail.("receiver did not become ready")};
};
checkStopped={|name|
    var actualSynths,reply,deadline=Main.elapsedTime+2;
    while {~lbResources.notNil and: {Main.elapsedTime<deadline}} {0.01.wait};
    // CmdPeriod can leave the status watcher's cached count stale. Query the
    // server itself with a new responder, as the node-tree diagnosis confirmed.
    reply=OSCFunc({|msg| actualSynths=msg[3]},'/status.reply',s.addr);
    s.sendMsg('/status');
    while {actualSynths.isNil and: {Main.elapsedTime<deadline}} {0.01.wait};
    reply.free;
    [name,actualSynths,s.audioBusAllocator.blocks.size,s.bufferAllocator.blocks.size,~lbResources].postln;
    if(serverFailures>0) {fail.("queued server commands failed")};
    if(actualSynths!=0 or: {s.audioBusAllocator.blocks.size!=0} or:
        {s.bufferAllocator.blocks.size!=0} or: {~lbResources.notNil}) {fail.(name)};
};
finalEmergency={
    Routine({
        0.8.wait;checkStopped.("EMERGENCY_STOP");
        s.quit;0.3.wait;"LB_LIFECYCLE_PASSED".postln;0.exit;
    }).play(AppClock);
};
afterFirstEmergency={
    Routine({
        0.8.wait;checkStopped.("EMERGENCY_DURING_RELEASE");
        // Observe an allocated bus while startup is still waiting for the
        // server, then interrupt that exact load rather than an idle process.
        score.load;
        while {~lbResources.isNil} {0.001.wait};
        ["INTERRUPT_LOADING",~lbReady].postln;
        if(~lbReady==true) {fail.("missed the asynchronous loading window")};
        ~lbStop.value(true);0.6.wait;checkStopped.("LOADING_INTERRUPTION");
        // Recording must stay on this server even when it is not the default.
        "LB_RECORD_PATH".setenv(recordingPath);Server.default=Server.local;s=ownedServer;
        score.load;waitReady.value;
        destination.sendMsg('/t',0,116);destination.sendMsg('/c',0,12);
        0.1.wait;destination.sendMsg('/t',16,116);
        6.7.wait;checkStopped.("NATURAL_COMPLETION");
        {
            var sound=SoundFile.openRead(recordingPath), samples;
            if(sound.isNil) {fail.("missing live recording")};
            samples=FloatArray.newClear(sound.numFrames*sound.numChannels);
            sound.readData(samples);sound.close;
            if(samples.size<96000 or: {samples.abs.maxItem<0.001}) {fail.("empty live recording")};
            "OWNED_SERVER_RECORDING_PASSED".postln;
        }.value;
        "LB_RECORD_PATH".unsetenv;Server.default=ownedServer;s=ownedServer;
        score.load;waitReady.value;
        destination.sendMsg('/t',0,116);destination.sendMsg('/k',0,18);
        0.2.wait;CmdPeriod.run;finalEmergency.value;
    }).play(AppClock);
};
Routine({
    s.bootSync;
    score.load;waitReady.value;
    destination.sendMsg('/t',7,116);destination.sendMsg('/m',6,18);
    0.1.wait;
    if(~lbLastFrame!=7) {fail.("absolute frame")};
    destination.sendMsg('/t',0,130);0.1.wait;
    if(~lbLastFrame!=0) {fail.("reset")};
    destination.sendMsg('/t',"bad",116);destination.sendMsg('/m',-1,99);
    0.2.wait;
    if(~lbLastFrame!=0) {fail.("invalid packet changed the clock")};
    "FRAME_RESET_TEMPO_PAUSE_AND_VALIDATION_PASSED".postln;
    destination.sendMsg('/c',0,12);0.01.wait;
    score.load;waitReady.value;0.85.wait;
    if(s.audioBusAllocator.blocks.size!=1) {fail.("reevaluation leaked an audio bus")};
    "REEVALUATION_PASSED".postln;
    ~lbStop.value;0.04.wait;CmdPeriod.run;afterFirstEmergency.value;
}).play(AppClock);
)
