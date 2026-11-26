// The renderer supplies a private PipeWire runtime and a dedicated server port.
(
var owned, score = "SWF_TEST_SCORE".getenv;
var failures = 0, fail, waitReady, checkStopped, finish, afterEmergency;
Server.local.stopAliveThread;
owned = Server(\swfPrivate, NetAddr("127.0.0.1", "SWF_TEST_PORT".getenv.asInteger));
s = owned; Server.default = owned;
owned.options.numInputBusChannels = 0;
owned.options.numOutputBusChannels = 2;
owned.options.sampleRate = 48000;
owned.options.memSize = 131072;
OSCFunc({ |message| failures = failures + 1; ["SWF_SERVER_FAILURE", message].postln }, '/fail', owned.addr);
fail = { |message|
    ["SWF_LIFECYCLE_FAILED", message].postln;
    owned.quit; 1.exit; Error(message).throw;
};
waitReady = {
    var deadline = Main.elapsedTime + 15;
    while {~swfReady != true and: {Main.elapsedTime < deadline}} { 0.01.wait };
    if(~swfReady != true) { fail.("startup timeout") };
};
checkStopped = { |label|
    var count, watch, deadline = Main.elapsedTime + 3;
    while {~swfResources.notNil and: {Main.elapsedTime < deadline}} { 0.01.wait };
    watch = OSCFunc({ |message| count = message[3] }, '/status.reply', owned.addr);
    owned.sendMsg('/status');
    while {count.isNil and: {Main.elapsedTime < deadline}} { 0.01.wait };
    watch.free;
    [label, count, owned.audioBusAllocator.blocks.size, owned.bufferAllocator.blocks.size].postln;
    if(failures > 0 or: {count != 0 or: {owned.audioBusAllocator.blocks.size != 0 or: {
        owned.bufferAllocator.blocks.size != 0 or: {~swfResources.notNil}
    }}}) { fail.(label) };
};
finish = {
    Routine({
        0.8.wait;
        checkStopped.("SWF_REPEATED_EMERGENCY_STOP");
        owned.quit; 0.4.wait;
        "SWF_LIFECYCLE_PASSED".postln; 0.exit;
    }).play(AppClock);
};
afterEmergency = {
    Routine({
        0.8.wait; checkStopped.("SWF_EMERGENCY_STOP");
        ~swfPlay.(124, 4); waitReady.();
        21.wait; checkStopped.("SWF_NATURAL_COMPLETION");
        ~swfPlay.(88, 4); waitReady.(); 0.3.wait;
        ~swfStop.value; CmdPeriod.run; CmdPeriod.run; finish.();
    }).play(AppClock);
};
~swfSetupOnly = true; score.load;
Routine({
    var rejected = false, previous, loadingObserved = false, attempts = 0, deadline;
    owned.bootSync;
    ~swfPlay.(8, 8); ~swfStop.value;
    0.8.wait; checkStopped.("SWF_STARTUP_CANCELLATION");
    while {loadingObserved.not and: {attempts < 3}} {
        attempts = attempts + 1;
        ~swfPlay.(8, 8);
        deadline = Main.elapsedTime + 5;
        while {~swfResources.isNil and: {Main.elapsedTime < deadline}} { 0.001.wait };
        loadingObserved = ~swfResources.notNil and: {~swfReady != true};
        if(loadingObserved) {
            ["SWF_LOADING_WINDOW_OBSERVED", attempts,
                owned.bufferAllocator.blocks.size, ~swfReady].postln;
        };
        ~swfStop.value;
        0.8.wait;
        checkStopped.(if(loadingObserved,
            "SWF_LOADING_INTERRUPTION", "SWF_LOADING_WINDOW_RETRY"));
    };
    if(loadingObserved.not) { fail.("buffer-loading interval was not observed") };
    ~swfPlay.(12, 8); waitReady.();
    owned.prepareForRecord("SWF_LIVE_AUDIO".getenv); owned.sync;
    owned.record; 8.wait; owned.stopRecording; owned.sync; 0.4.wait;
    previous = ~swfResources;
    try { ~swfPlay.(128, 8) } { |error| rejected = true };
    if(rejected.not or: {~swfResources !== previous or: {~swfReady != true}}) {
        fail.("invalid range altered playback")
    };
    "SWF_INVALID_RANGE_PRESERVED_PLAYBACK".postln;
    // Reload the saved entry point while a sung phrase and its reverb are active.
    score.load; ~swfPlay.(12, 8); waitReady.(); 0.8.wait;
    if(owned.audioBusAllocator.blocks.size != 1 or: {owned.bufferAllocator.blocks.size != 5}) {
        fail.("reevaluation resource count")
    };
    "SWF_REEVALUATION_PASSED".postln;
    ~swfStop.value; 0.8.wait; checkStopped.("SWF_EXPLICIT_STOP");
    ~swfPlay.(64, 8); waitReady.(); 0.6.wait;
    CmdPeriod.run; afterEmergency.();
}).play(AppClock);
)
