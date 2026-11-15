// The renderer supplies a private PipeWire runtime and a dedicated server port.
(
var owned, score = "SWT_TEST_SCORE".getenv;
var failures = 0, fail, waitReady, checkStopped, finish, afterEmergency;
Server.local.stopAliveThread;
owned = Server(\swtPrivate, NetAddr("127.0.0.1", "SWT_TEST_PORT".getenv.asInteger));
s = owned; Server.default = owned;
owned.options.numInputBusChannels = 0;
owned.options.numOutputBusChannels = 2;
owned.options.sampleRate = 48000;
owned.options.memSize = 131072;
OSCFunc({ |message| failures = failures + 1; ["SWT_SERVER_FAILURE", message].postln }, '/fail', owned.addr);
fail = { |message|
    ["SWT_LIFECYCLE_FAILED", message].postln;
    owned.quit; 1.exit; Error(message).throw;
};
waitReady = {
    var deadline = Main.elapsedTime + 15;
    while {~swtReady != true and: {Main.elapsedTime < deadline}} { 0.01.wait };
    if(~swtReady != true) { fail.("startup timeout") };
};
checkStopped = { |label|
    var count, watch, deadline = Main.elapsedTime + 3;
    while {~swtResources.notNil and: {Main.elapsedTime < deadline}} { 0.01.wait };
    watch = OSCFunc({ |message| count = message[3] }, '/status.reply', owned.addr);
    owned.sendMsg('/status');
    while {count.isNil and: {Main.elapsedTime < deadline}} { 0.01.wait };
    watch.free;
    [label, count, owned.audioBusAllocator.blocks.size, owned.bufferAllocator.blocks.size].postln;
    if(failures > 0 or: {count != 0 or: {owned.audioBusAllocator.blocks.size != 0 or: {
        owned.bufferAllocator.blocks.size != 0 or: {~swtResources.notNil}
    }}}) { fail.(label) };
};
finish = {
    Routine({
        0.8.wait;
        checkStopped.("SWT_REPEATED_EMERGENCY_STOP");
        owned.quit; 0.4.wait;
        "SWT_LIFECYCLE_PASSED".postln; 0.exit;
    }).play(AppClock);
};
afterEmergency = {
    Routine({
        0.8.wait; checkStopped.("SWT_EMERGENCY_STOP");
        ~swtPlay.(); waitReady.();
        41.wait; checkStopped.("SWT_NATURAL_COMPLETION");
        ~swtPlay.(); waitReady.(); 0.3.wait;
        ~swtStop.value; CmdPeriod.run; CmdPeriod.run; finish.();
    }).play(AppClock);
};
~swtSetupOnly = true; score.load;
Routine({
    var loadingObserved = false, attempts = 0, deadline;
    owned.bootSync;
    ~swtPlay.(); ~swtStop.value;
    0.8.wait; checkStopped.("SWT_STARTUP_CANCELLATION");
    while {loadingObserved.not and: {attempts < 3}} {
        attempts = attempts + 1;
        ~swtPlay.();
        deadline = Main.elapsedTime + 5;
        while {~swtResources.isNil and: {Main.elapsedTime < deadline}} { 0.001.wait };
        loadingObserved = ~swtResources.notNil and: {~swtReady != true};
        if(loadingObserved) {
            ["SWT_LOADING_WINDOW_OBSERVED", attempts,
                owned.bufferAllocator.blocks.size, ~swtReady].postln;
        };
        ~swtStop.value;
        0.8.wait;
        checkStopped.(if(loadingObserved,
            "SWT_LOADING_INTERRUPTION", "SWT_LOADING_WINDOW_RETRY"));
    };
    if(loadingObserved.not) { fail.("buffer-loading interval was not observed") };
    ~swtPlay.(); waitReady.();
    owned.prepareForRecord("SWT_LIVE_AUDIO".getenv); owned.sync;
    owned.record; 8.wait; owned.stopRecording; owned.sync; 0.4.wait;
    score.load; ~swtPlay.(); waitReady.(); 0.8.wait;
    if(owned.audioBusAllocator.blocks.size != 1 or: {owned.bufferAllocator.blocks.size != 2}) {
        fail.("reevaluation resource count")
    };
    "SWT_REEVALUATION_PASSED".postln;
    ~swtStop.value; 0.8.wait; checkStopped.("SWT_EXPLICIT_STOP");
    ~swtPlay.(); waitReady.(); 0.6.wait;
    CmdPeriod.run; afterEmergency.();
}).play(AppClock);
)
