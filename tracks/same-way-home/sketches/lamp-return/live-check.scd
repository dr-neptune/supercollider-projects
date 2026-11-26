// Selected passage: zero-based bars 64–88 (user bars 65–88). No interactive Emacs claim.
// The renderer supplies a private PipeWire runtime and a dedicated server port.
(
var owned, score = "SWI_TEST_SCORE".getenv;
var failures = 0, fail, waitReady, checkStopped, finish, afterEmergency;
Server.local.stopAliveThread;
owned = Server(\swiPrivate, NetAddr("127.0.0.1", "SWI_TEST_PORT".getenv.asInteger));
s = owned; Server.default = owned;
owned.options.numInputBusChannels = 0;
owned.options.numOutputBusChannels = 2;
owned.options.sampleRate = 48000;
owned.options.memSize = 131072;
OSCFunc({ |message| failures = failures + 1; ["SWI_SERVER_FAILURE", message].postln }, '/fail', owned.addr);
fail = { |message|
    ["SWI_LIFECYCLE_FAILED", message].postln;
    owned.quit; 1.exit; Error(message).throw;
};
waitReady = {
    var deadline = Main.elapsedTime + 15;
    while {~swiReady != true and: {~swiLastError.isNil and: {Main.elapsedTime < deadline}}} { 0.01.wait };
    if(~swiReady != true) { fail.("startup timeout") };
};
checkStopped = { |label|
    var count, watch, deadline = Main.elapsedTime + 3;
    while {~swiResources.notNil and: {Main.elapsedTime < deadline}} { 0.01.wait };
    watch = OSCFunc({ |message| count = message[3] }, '/status.reply', owned.addr);
    owned.sendMsg('/status');
    while {count.isNil and: {Main.elapsedTime < deadline}} { 0.01.wait };
    watch.free;
    [label, count, owned.audioBusAllocator.blocks.size, owned.bufferAllocator.blocks.size].postln;
    if(failures > 0 or: {count != 0 or: {owned.audioBusAllocator.blocks.size != 0 or: {
        owned.bufferAllocator.blocks.size != 0 or: {~swiResources.notNil}
    }}}) { fail.(label) };
};
finish = {
    Routine({
        0.8.wait;
        checkStopped.("SWI_REPEATED_EMERGENCY_STOP");
        owned.quit; 0.4.wait;
        "SWI_LIFECYCLE_PASSED".postln; 0.exit;
    }).play(AppClock);
};
afterEmergency = {
    Routine({
        0.8.wait; checkStopped.("SWI_EMERGENCY_STOP");
        ~swiPlay.(64, 24); waitReady.();
        (0.12 + (24 * 4 * 60 / 156) + 12 + 1.0).wait; checkStopped.("SWI_NATURAL_COMPLETION");
        ~swiPlay.(64, 24); waitReady.(); 0.3.wait;
        ~swiStop.value; CmdPeriod.run; CmdPeriod.run; finish.();
    }).play(AppClock);
};
~swiSetupOnly = true; score.load;
Routine({
    var rejected = false, previous, loadingObserved = false, attempts = 0, deadline;
    owned.bootSync;
    ~swiPlay.(64, 24); ~swiStop.value;
    0.8.wait; checkStopped.("SWI_STARTUP_CANCELLATION");
    while {loadingObserved.not and: {attempts < 3}} {
        attempts = attempts + 1;
        ~swiPlay.(64, 24);
        deadline = Main.elapsedTime + 5;
        while {~swiResources.isNil and: {Main.elapsedTime < deadline}} { 0.001.wait };
        loadingObserved = ~swiResources.notNil and: {~swiReady != true};
        if(loadingObserved) {
            ["SWI_LOADING_WINDOW_OBSERVED", attempts,
                owned.bufferAllocator.blocks.size, ~swiReady].postln;
        };
        ~swiStop.value;
        0.8.wait;
        checkStopped.(if(loadingObserved,
            "SWI_LOADING_INTERRUPTION", "SWI_LOADING_WINDOW_RETRY"));
    };
    if(loadingObserved.not) { fail.("buffer-loading interval was not observed") };
    ~swiPlay.(64, 24); waitReady.();
    owned.prepareForRecord("SWI_LIVE_AUDIO".getenv); owned.sync;
    owned.record; 8.wait; owned.stopRecording; owned.sync; 0.4.wait;
    previous = ~swiResources;
    try { ~swiPlay.(160, 8) } { |error| rejected = true };
    if(rejected.not or: {~swiResources !== previous or: {~swiReady != true}}) {
        fail.("invalid range altered playback")
    };
    "SWI_INVALID_RANGE_PRESERVED_PLAYBACK".postln;
    // Reload the saved entry point while a sung phrase and its reverb are active.
    score.load; ~swiPlay.(64, 24); waitReady.(); 0.8.wait;
    if(owned.audioBusAllocator.blocks.size != 1 or: {owned.bufferAllocator.blocks.size != 6}) {
        fail.("reevaluation resource count")
    };
    "SWI_REEVALUATION_PASSED".postln;
    ~swiStop.value; 0.8.wait; checkStopped.("SWI_EXPLICIT_STOP");
    ~swiPlay.(64, 24); waitReady.(); 0.6.wait;
    CmdPeriod.run; afterEmergency.();
}).play(AppClock);
)
