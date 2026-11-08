// Native warm-corridor Bloom player only. Use a dedicated interpreter/server
// and private PipeWire runtime; this replaces the historical IDM receiver test.
(
var root="LB_BLOOM_PROJECT_ROOT".getenv,owned,score,player,fail,waitReady,checkStopped;
var failures=0,sentinel,sentinelGroup,sentinelFreed=false,afterRace,afterRepeat,finish;
var expectedBuffers,loadScore,waitForShutdown,afterScopedEmergency,mode="LB_BLOOM_FIXTURE".getenv=="1";
fail={ |message|
    ["LB_BLOOM_LIFECYCLE_FAILED",message].postln;
    if(owned.notNil) {owned.quit};1.exit;Error(message.asString).throw;
};
if(root.isNil or: {"LB_BLOOM_TEST_PORT".getenv.isNil}) {fail.("Dedicated test environment required")};
score=root+/+"tracks/lattice-bloom/score.scd";
player=root+/+"tracks/lattice-bloom/parts/bloom-player.scd";
if(File.exists(player).not) {fail.("native player is missing")};
Server.local.stopAliveThread;
Server.local.addr=NetAddr("127.0.0.1",("LB_BLOOM_UNUSED_PORT".getenv).asInteger);
owned=Server(\lbBloomPrivate,NetAddr("127.0.0.1",("LB_BLOOM_TEST_PORT".getenv).asInteger));
s=owned;Server.default=owned;
owned.options.numInputBusChannels=0;owned.options.numOutputBusChannels=2;
owned.options.sampleRate=48000;owned.options.memSize=8192;owned.options.numWireBufs=64;
OSCFunc({ |msg| failures=failures+1;["LB_BLOOM_SERVER_FAILURE",msg].postln },'/fail',owned.addr).fix;
waitReady={
    var deadline=Main.elapsedTime+20;
    while {~lbBloomReady!=true and: {Main.elapsedTime<deadline}} {0.01.wait};
    if(~lbBloomReady!=true) {fail.(["startup timeout",~lbBloomLastError])};
};
checkStopped={ |label,expectedSynths=0|
    var count,watch,deadline=Main.elapsedTime+5;
    while {~lbBloomResources.notNil and: {Main.elapsedTime<deadline}} {0.01.wait};
    watch=OSCFunc({ |msg| count=msg[3] },'/status.reply',owned.addr);
    owned.sendMsg('/status');
    while {count.isNil and: {Main.elapsedTime<deadline}} {0.01.wait};watch.free;
    [label,count,owned.audioBusAllocator.blocks.size,owned.bufferAllocator.blocks.size,~lbBloomResources].postln;
    if(failures>0 or: {count!=expectedSynths or: {owned.audioBusAllocator.blocks.size!=0 or: {
        owned.bufferAllocator.blocks.size!=0 or: {~lbBloomResources.notNil or: {~lbBloomReady==true}}}}}) {
        fail.(label)
    };
};
waitForShutdown={
    var deadline=Main.elapsedTime+8;
    owned.quit;
    while {owned.serverRunning and: {Main.elapsedTime<deadline}} {0.05.wait};
    if(owned.serverRunning) {fail.("private server did not quit")};
};
loadScore={
    ~lbBloomSetupOnly=true;
    if(mode) {
        // Real SC buffers, synth, clock and server exercise ownership before
        // the canonical score is available. The default run always uses music.
        ~lbBloomDefinitions=[SynthDef(\lbBloomLifecycleProbe,{ |out=0,buf=0|
            Out.ar(out,PlayBuf.ar(2,buf,BufRateScale.kr(buf),loop:1)*0.001)
        })];
        ~lbBloomFiles=["piano-d5.wav","vowel-aa.wav","vowel-uw.wav"].collect {
            |name| root+/+"tracks/lattice-bloom/samples/warm-corridor"+/+name
        };
        ~lbBloomMakeScore={ |first=0,count=104,bus=16,group=1000,createGroup=true,nextID,bufferIDs|
            var rows=List.new,performance,id=nextID.();
            if(createGroup) {rows.add([0,[\g_new,group,0,0]])};
            rows.add([0.02,[\s_new,\lbBloomLifecycleProbe,id,0,group,\buf,bufferIDs[0]]]);
            rows.add([0.6,[\n_free,group]]);rows.add([0.65,[0]]);
            performance=Score.new;performance.score=rows.asArray;performance.sort;performance
        };
        player.load;
    } {score.load};
    if(~lbBloomPlay.isKindOf(Function).not) {fail.("native play function is missing")};
    expectedBuffers=~lbBloomFiles.size;
};
finish={
    Routine({
        0.8.wait;checkStopped.("EMERGENCY_STOP");
        waitForShutdown.();0.3.wait;
        if(mode) {"LB_BLOOM_FIXTURE_LIFECYCLE_PASSED".postln} {"LB_BLOOM_LIFECYCLE_PASSED".postln};
        0.exit;
    }).play(AppClock);
};
afterRepeat={
    Routine({
        var deadline;
        0.8.wait;checkStopped.("REPEATED_EMERGENCY_STOP");
        ~lbBloomPlay.(103,1);waitReady.();
        deadline=Main.elapsedTime+40;
        while {~lbBloomResources.notNil and: {Main.elapsedTime<deadline}} {0.05.wait};
        checkStopped.("NATURAL_COMPLETION");
        // Boot a small actual pool, then falsify only the language option.
        // The free-pool check must still reject it before allocating a take.
        waitForShutdown.();owned.options.memSize=8192;owned.bootSync;
        owned.options.memSize=65536;~lbBloomPlay.(0,1);0.8.wait;
        if(~lbBloomLastError.isNil or: {~lbBloomReady==true or: {~lbBloomResources.notNil}}) {
            fail.("actual memory guard did not reject the undersized pool")
        };
        checkStopped.("STALE_MEMORY_OPTIONS_REJECTED");
        waitForShutdown.();owned.options.memSize=8192;owned.options.numWireBufs=64;
        ~lbBloomPlay.(0,1);waitReady.();0.2.wait;CmdPeriod.run;finish.();
    }).play(AppClock);
};
afterRace={
    Routine({
        0.8.wait;checkStopped.("STOP_THEN_EMERGENCY");
        ~lbBloomPlay.(0,1);waitReady.();0.2.wait;
        CmdPeriod.run;CmdPeriod.run;afterRepeat.();
    }).play(AppClock);
};
afterScopedEmergency={
    Routine({
        0.8.wait;checkStopped.("SCOPED_EMERGENCY_WITH_GLOBAL_FREE_DISABLED",1);
        {
            var found=false,reply,deadline=Main.elapsedTime+3;
            reply=OSCFunc({ |msg| if(msg[1]==sentinel.nodeID) {found=true} },'/n_info',owned.addr);
            owned.sendMsg('/n_query',sentinel.nodeID);
            while {found.not and: {Main.elapsedTime<deadline}} {0.01.wait};reply.free;
            if(found.not or: {owned.serverRunning.not}) {fail.("scoped emergency touched unrelated work")};
        }.value;
        CmdPeriod.freeServers=true;
        sentinelGroup.free;owned.sync;Server.default=owned;
        ~lbBloomPlay.(0,1);waitReady.();0.2.wait;
        ~lbBloomStop.value;CmdPeriod.run;afterRace.();
    }).play(AppClock);
};
loadScore.();
if(owned.serverRunning or: {~lbBloomResources.notNil or: {~lbBloomReady==true}}) {
    fail.("setup-only loading started playback")
};
"SETUP_ONLY_DID_NOT_AUTOPLAY".postln;
Routine({
    var deadline,oldStop,previous,rejected,memory,wires;
    ~lbBloomPlay.(0,1);deadline=Main.elapsedTime+15;
    while {(~lbBloomResources.isNil or: {~lbBloomResources[\bus].isNil}) and: {
        Main.elapsedTime<deadline}} {0.001.wait};
    if(~lbBloomResources.isNil or: {~lbBloomResources[\bus].isNil or: {~lbBloomReady==true}}) {
        fail.("missed owned asynchronous loading window")
    };
    if(owned.options.memSize<65536 or: {owned.options.numWireBufs<1024}) {
        fail.("cold-start memory/wire options were not raised")
    };
    ~lbBloomStop.value;0.8.wait;checkStopped.("LOADING_INTERRUPTION");
    // A silent sibling is unrelated to the player. Explicit stop/reload must
    // leave both its server-side node and the server itself alive.
    SynthDef(\lbBloomLifecycleSentinel,{Out.ar(0,Silent.ar(2))}).send(owned);owned.sync;
    sentinelGroup=Group.tail(owned.defaultGroup);
    sentinel=Synth.head(sentinelGroup,\lbBloomLifecycleSentinel);
    sentinel.onFree {sentinelFreed=true};owned.sync;
    Server.default=Server.local;s=owned;~lbBloomPlay.(0,1);waitReady.();
    if(~lbBloomResources[\server]!==owned) {fail.("playback changed server ownership")};
    previous=~lbBloomResources;
    [[104,1],[-1,1],[0,0],[0,-1],[0,1.5],["0",1]].do { |args|
        rejected=false;try {~lbBloomPlay.(*args)} {rejected=true};
        if(rejected.not or: {~lbBloomResources!==previous or: {~lbBloomReady!=true}}) {
            fail.(["invalid input changed active take",args])
        };
    };
    memory=owned.options.memSize;wires=owned.options.numWireBufs;
    owned.options.memSize=8192;rejected=false;try {~lbBloomPlay.(0,1)} {rejected=true};
    if(rejected.not or: {~lbBloomResources!==previous}) {fail.("running low-memory guard")};
    owned.options.memSize=memory;owned.options.numWireBufs=64;
    rejected=false;try {~lbBloomPlay.(0,1)} {rejected=true};
    if(rejected.not or: {~lbBloomResources!==previous}) {fail.("running low-wire guard")};
    owned.options.numWireBufs=wires;
    "INVALID_INPUT_AND_RUNNING_OPTIONS_PRESERVED_ACTIVE_TAKE".postln;
    oldStop=~lbBloomStop;loadScore.();~lbBloomPlay.(0,1);waitReady.();
    oldStop.value;0.1.wait;
    if(~lbBloomReady!=true or: {owned.audioBusAllocator.blocks.size!=1 or: {
        owned.bufferAllocator.blocks.size!=expectedBuffers}}) {fail.("reevaluation resource ownership")};
    "REEVALUATION_AND_STALE_STOP_PASSED".postln;
    ~lbBloomStop.value;~lbBloomStop.value;0.8.wait;
    checkStopped.("EXPLICIT_STOP",1);
    if(sentinelFreed or: {owned.serverRunning.not}) {fail.("explicit stop touched unrelated work")};
    "UNRELATED_GROUP_AND_SYNTH_SURVIVED_EXPLICIT_STOP".postln;
    ~lbBloomPlay.(0,1);waitReady.();0.2.wait;
    CmdPeriod.freeServers=false;CmdPeriod.run;afterScopedEmergency.();
}).play(AppClock);
)
