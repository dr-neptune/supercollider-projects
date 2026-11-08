// Same Way Home — SooperLooper + Chow Tape listening pass, eight bars at 116 BPM.
// Evaluate with bin/sclang. SWH_TAPE_LEVEL sets the return level (default 0.10).
// SWH_TAPE_REFERENCE=1 plays the original alone. SWH_TAPE_SCORE_OSC exports NRT.
// The recorded loop performance and its preparation are documented in
// tracks/same-way-home/samples/same-way-home-tape.json and the saved sooperlooper/ session.
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var root = if(file.isNil, { "tracks/same-way-home".absolutePath }, { file.dirname.dirname });
var paths = ["reference.wav", "tape-return.wav"].collect { |name| root +/+ "samples/tape" +/+ name };
var oscPath = "SWH_TAPE_SCORE_OSC".getenv;
var level = if("SWH_TAPE_REFERENCE".getenv == "1", 0,
    { ("SWH_TAPE_LEVEL".getenv ? "0.10").asFloat.clip(0, 1) });
var definition, duration, soundFile, score;

paths.do { |path| if(File.exists(path).not) { Error("Missing tape source: " ++ path).throw } };
soundFile = SoundFile.openRead(paths[0]);
duration = soundFile.numFrames / soundFile.sampleRate;
soundFile.close;
definition = SynthDef(\swhTapePreview, { |referenceBuffer, tapeBuffer, tapeLevel = 0.1|
    var original = PlayBuf.ar(2, referenceBuffer, BufRateScale.kr(referenceBuffer));
    var tape = PlayBuf.ar(2, tapeBuffer, BufRateScale.kr(tapeBuffer));
    var env = EnvGen.kr(Env.linen(0.003, (BufDur.kr(referenceBuffer) - 0.103).max(0), 0.1),
        doneAction: Done.freeGroup);
    Out.ar(0, Limiter.ar(LeakDC.ar(original + (tape * tapeLevel)), 0.9, 0.005) * env);
});

if(oscPath.notNil) {
    score = Score([
        [0, [\d_recv, definition.asBytes]],
        [0, [\b_allocRead, 0, paths[0]]],
        [0, [\b_allocRead, 1, paths[1]]],
        [0.1, [\g_new, 1000, 0, 1]],
        [0.15, [\s_new, \swhTapePreview, 1001, 0, 1000,
            \referenceBuffer, 0, \tapeBuffer, 1, \tapeLevel, level]],
        [duration + 0.3, [\b_free, 0]],
        [duration + 0.3, [\b_free, 1]],
        [duration + 0.85, [0]]
    ]);
    score.write(oscPath);
    "TAPE_PREVIEW_SCORE_READY".postln;
    0.exit;
} {
    ~swhTapeLoading.tryPerform(\stop);
    ~swhTapeGroup.tryPerform(\free);
    ~swhTapeLoading = Routine({
        var group, buffers = List.new, alive = true;
        s.bootSync;
        definition.add;
        s.sync;
        group = Group.head(s.defaultGroup);
        ~swhTapeGroup = group;
        group.onFree {
            alive = false;
            buffers.do(_.free);
            if(~swhTapeGroup === group) { ~swhTapeGroup = nil };
        };
        paths.do { |path| buffers.add(Buffer.read(s, path)) };
        s.sync;
        if(alive) {
            Synth.tail(group, \swhTapePreview,
                [\referenceBuffer, buffers[0], \tapeBuffer, buffers[1], \tapeLevel, level]);
            ("Same Way Home — tape loop return at " ++ level).postln;
        };
    }).play(AppClock);
};
)
