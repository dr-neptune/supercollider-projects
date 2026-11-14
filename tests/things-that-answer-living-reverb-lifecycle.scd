// Dedicated private-audio harness only. Never run in the user's editor server.
(
var root="TTA_PROJECT_ROOT".getenv,owned,fail,waitReady,checkStopped,finish;
var acceptedDefinition;
var failures=0,score=root+/+"tracks/things-that-answer/sketches/living-reverb-v3.scd";
Server.local.stopAliveThread;
Server.local.addr=NetAddr("127.0.0.1",("TTA_UNUSED_PORT".getenv).asInteger);
owned=Server(\ttaPrivate,NetAddr("127.0.0.1",("TTA_TEST_PORT".getenv).asInteger));
s=owned;Server.default=owned;
owned.options.numInputBusChannels=0;owned.options.numOutputBusChannels=2;
owned.options.sampleRate=48000;owned.options.memSize=32768;
OSCFunc({ |msg| failures=failures+1;["TTA_SERVER_FAILURE",msg].postln },'/fail',owned.addr);
fail={ |message| ["TTA_LIFECYCLE_FAILED",message].postln;owned.quit;1.exit };
waitReady={
    var deadline=Main.elapsedTime+15;
    while {~ttaReady!=true and: {Main.elapsedTime<deadline}} {0.01.wait};
    if(~ttaReady!=true) {fail.("startup timeout")};
};
checkStopped={ |label|
    var count,watch,deadline=Main.elapsedTime+3;
    while {~ttaResources.notNil and: {Main.elapsedTime<deadline}} {0.01.wait};
    watch=OSCFunc({ |msg| count=msg[3] },'/status.reply',owned.addr);
    owned.sendMsg('/status');
    while {count.isNil and: {Main.elapsedTime<deadline}} {0.01.wait};watch.free;
    [label,count,owned.audioBusAllocator.blocks.size,owned.bufferAllocator.blocks.size].postln;
    if(failures>0 or: {count!=0 or: {owned.audioBusAllocator.blocks.size!=0 or: {
        owned.bufferAllocator.blocks.size!=0 or: {~ttaResources.notNil}}}}) {fail.(label)};
};
finish={
    Routine({
        0.8.wait;checkStopped.("EMERGENCY_STOP");
        owned.quit;0.3.wait;"TTA_ALIVE_LIFECYCLE_PASSED".postln;0.exit;
    }).play(AppClock);
};
~ttaAliveSetupOnly=true;score.load;acceptedDefinition=~ttaPeakBloomDef;
Routine({
    var deadline;
    owned.bootSync;
    ~ttaAlivePlay.("moving");
    if(~ttaPeakBloomDef!==acceptedDefinition) {fail.("accepted B definition changed by live variant")};deadline=Main.elapsedTime+10;
    while {~ttaResources.isNil and: {Main.elapsedTime<deadline}} {0.001.wait};
    if(~ttaResources.isNil or: {~ttaReady==true}) {fail.("missed owned loading window")};
    ~ttaStop.value;0.8.wait;checkStopped.("LOADING_INTERRUPTION");
    ~ttaAlivePlay.("moving");waitReady.();0.5.wait;
    ~ttaAlivePlay.("moving");waitReady.();0.8.wait;
    if(owned.audioBusAllocator.blocks.size!=1 or: {owned.bufferAllocator.blocks.size!=7}) {
        fail.("reevaluation resource count")
    };
    "REEVALUATION_PASSED".postln;
    if(~ttaResources[\group].isNil or: {~ttaResources[\bus].isNil}) {fail.("owned resource lookup")};
    Synth.tail(~ttaResources[\group],\ttaPeakBloom,[\in,~ttaResources[\bus].index,\amount,0.1]).get(\motion,{ |v| if(v!=1) {fail.("moving definition not loaded")} {"MOVING_DEFINITION_CONFIRMED".postln} });0.2.wait;
    ~ttaStop.value;0.8.wait;checkStopped.("EXPLICIT_STOP");
    ~ttaAlivePlay.("moving");waitReady.();(~ttaAliveDuration+0.8).wait;checkStopped.("NATURAL_COMPLETION");
    ~ttaAlivePlay.("moving");waitReady.();0.6.wait;Synth.tail(~ttaResources[\group],\ttaPeakBloom,[\in,~ttaResources[\bus].index,\amount,0.1]).get(\motion,{ |v| if(v!=1) {fail.("moving definition not loaded")} {"MOVING_DEFINITION_CONFIRMED".postln} });0.2.wait;CmdPeriod.run;finish.();
}).play(AppClock);
)
