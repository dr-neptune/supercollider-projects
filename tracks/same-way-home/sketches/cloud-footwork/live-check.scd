// Selected passage: zero-based bars 28–40 (user bars 29–40). No interactive Emacs claim.
// The renderer supplies a private PipeWire runtime and a dedicated server port.
(
var owned, score = "SWX_TEST_SCORE".getenv;
var failures = 0, fail, waitReady, checkStopped, finish, afterEmergency;
Server.local.stopAliveThread;
owned = Server(\swxPrivate, NetAddr("127.0.0.1", "SWX_TEST_PORT".getenv.asInteger));
s = owned; Server.default = owned;
owned.options.numInputBusChannels = 0;
owned.options.numOutputBusChannels = 2;
owned.options.sampleRate = 48000;
owned.options.memSize = 131072;
OSCFunc({ |message| failures = failures + 1; ["SWX_SERVER_FAILURE", message].postln }, '/fail', owned.addr);
fail = { |message|
    ["SWX_LIFECYCLE_FAILED", message].postln;
    owned.quit; 1.exit; Error(message).throw;
};
waitReady = {
    var deadline = Main.elapsedTime + 15;
    while {~swxReady != true and: {~swxLastError.isNil and: {Main.elapsedTime < deadline}}} { 0.01.wait };
    if(~swxReady != true) { fail.("startup timeout") };
};
checkStopped = { |label|
    var count, watch, deadline = Main.elapsedTime + 3;
    while {~swxResources.notNil and: {Main.elapsedTime < deadline}} { 0.01.wait };
    watch = OSCFunc({ |message| count = message[3] }, '/status.reply', owned.addr);
    owned.sendMsg('/status');
    while {count.isNil and: {Main.elapsedTime < deadline}} { 0.01.wait };
    watch.free;
    [label, count, owned.audioBusAllocator.blocks.size, owned.bufferAllocator.blocks.size].postln;
    if(failures > 0 or: {count != 0 or: {owned.audioBusAllocator.blocks.size != 0 or: {
        owned.bufferAllocator.blocks.size != 0 or: {~swxResources.notNil}
    }}}) { fail.(label) };
};
finish = {
    Routine({
        0.8.wait;
        checkStopped.("SWX_REPEATED_EMERGENCY_STOP");
        owned.quit; 0.4.wait;
        "SWX_LIFECYCLE_PASSED".postln; 0.exit;
    }).play(AppClock);
};
afterEmergency = {
    Routine({
        0.8.wait; checkStopped.("SWX_EMERGENCY_STOP");
        ~swxPlay.(28, 12); waitReady.();
        (0.12 + (12 * 4 * 60 / 156) + 12 + 1.0).wait; checkStopped.("SWX_NATURAL_COMPLETION");
        ~swxPlay.(28, 12); waitReady.(); 0.3.wait;
        ~swxStop.value; CmdPeriod.run; CmdPeriod.run; finish.();
    }).play(AppClock);
};
~swxSetupOnly = true; score.load;
Routine({
    var rejected = false, previous, loadingObserved = false, attempts = 0, deadline;
    owned.bootSync;
    ~swxPlay.(28, 12); ~swxStop.value;
    0.8.wait; checkStopped.("SWX_STARTUP_CANCELLATION");
    while {loadingObserved.not and: {attempts < 3}} {
        attempts = attempts + 1;
        ~swxPlay.(28, 12);
        deadline = Main.elapsedTime + 5;
        while {~swxResources.isNil and: {Main.elapsedTime < deadline}} { 0.001.wait };
        loadingObserved = ~swxResources.notNil and: {~swxReady != true};
        if(loadingObserved) {
            ["SWX_LOADING_WINDOW_OBSERVED", attempts,
                owned.bufferAllocator.blocks.size, ~swxReady].postln;
        };
        ~swxStop.value;
        0.8.wait;
        checkStopped.(if(loadingObserved,
            "SWX_LOADING_INTERRUPTION", "SWX_LOADING_WINDOW_RETRY"));
    };
    if(loadingObserved.not) { fail.("buffer-loading interval was not observed") };
    ~swxPlay.(28, 12); waitReady.();
    owned.prepareForRecord("SWX_LIVE_AUDIO".getenv); owned.sync;
    owned.record; 8.wait; owned.stopRecording; owned.sync; 0.4.wait;
    previous = ~swxResources;
    try { ~swxPlay.(176, 8) } { |error| rejected = true };
    if(rejected.not or: {~swxResources !== previous or: {~swxReady != true}}) {
        fail.("invalid range altered playback")
    };
    "SWX_INVALID_RANGE_PRESERVED_PLAYBACK".postln;
    // Reload the saved entry point while a sung phrase and its reverb are active.
    score.load; ~swxPlay.(28, 12); waitReady.(); 0.8.wait;
    if(owned.audioBusAllocator.blocks.size != 1 or: {owned.bufferAllocator.blocks.size != 6}) {
        fail.("reevaluation resource count")
    };
    "SWX_REEVALUATION_PASSED".postln;
    ~swxStop.value; 0.8.wait; checkStopped.("SWX_EXPLICIT_STOP");
    ~swxPlay.(28, 12); waitReady.(); 0.6.wait;
    CmdPeriod.run; afterEmergency.();
}).play(AppClock);
)
