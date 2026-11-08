// Same Way Home — sung D4–F4–D4 and A3–E4–D4 phrases at 116 BPM.
// Evaluate the whole file to audition the vocal layers and effects by themselves.
// Words: "Take your time. I left the light on."
// Lily, ElevenLabs v4, seed 117, prompted to sing softly with sustained notes.
// WORLD sets the pitches, Rubber Band R3 shapes the vowels, and REAPER edits the stereo comp.
// Lead onsets are 0, 3, and 6 beats per phrase, with quiet pickups and answering fragments.
// Reopen tracks/same-way-home/reaper/same-way-home-vocals.rpp to edit the comp. Its first bar is a pickup.
// The lamplit intro places these phrases at bars 5 and 9 over "The lamp comes on".
// Callum adds three raw screamed answers. Pass maleLevel: 0 for Lily alone.
// Replay with ~swhVocalDemo.stop; ~swhVocalDemo = ~swhVocalPhrase.().play(SystemClock);
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var directory = if(file.isNil) { "tracks/same-way-home/samples".absolutePath } {
    file.absolutePath.dirname.dirname +/+ "samples"
};
var sample = directory +/+ "same-way-home-vocal-comp.wav";
var maleSample = directory +/+ "same-way-home-male-raw.wav";
var setupOnly = ~swhVocalSetupOnly ? false;
var oscPath = "SWH_VOCAL_SCORE_OSC".getenv;
var beat = 60 / 116, tail = 12, voice, maleVoice, effect, score;

if(File.exists(sample).not) { Error("Vocal sample missing at " ++ sample).throw };

voice = SynthDef(\swhVocalSung, { |out = 0, bufnum = 0, amp = 0.65, pan = 0|
    var sung = PlayBuf.ar(2, bufnum, BufRateScale.kr(bufnum));
    var body = LPF.ar(HPF.ar(LeakDC.ar(sung), 140), 4900);
    var env = EnvGen.kr(Env.linen(0.04, (BufDur.kr(bufnum) - 0.39).max(0), 0.35), doneAction: 2);
    var signal = (body * 1.5).tanh / 1.5 * env * amp;
    Out.ar(out, Balance2.ar(signal[0], signal[1], pan));
});

maleVoice = SynthDef(\swhVocalRasp, { |out = 0, dryOut = 0, bufnum = 0, amp = 0.34,
        pan = -0.12, drive = 11, dryLevel = 0.30, send = 0.60|
    var sung = PlayBuf.ar(1, bufnum, BufRateScale.kr(bufnum));
    var body = LPF.ar(HPF.ar(LeakDC.ar(sung), 140), 6200);
    var distorted = (body * drive).tanh * 0.45;
    var tone = LPF.ar((body * 0.25) + (distorted * 0.75), 5000);
    var env = EnvGen.kr(Env.linen(0.04, (BufDur.kr(bufnum) - 0.39).max(0), 0.35), doneAction: 2);
    var signal = Pan2.ar(tone * env * amp, pan);
    Out.ar(out, signal * send);
    // Blend a little of the raw attack with the shared reverb and delay.
    Out.ar(dryOut, signal * dryLevel);
});

effect = SynthDef(\swhVocalSungSpace, { |in = 0, out = 0, gate = 1, amp = 1, wetLevel = 0.45|
    var dry = In.ar(in, 2);
    var softened = LPF.ar((dry * 2).tanh / 2, 3700);
    var double = PitchShift.ar(softened.reverse, 0.16, [0.995, 1.005], 0, 0.012);
    var width = DelayC.ar(double, 0.06,
        SinOsc.kr([0.13, 0.17], [0, pi]).range(0.024, 0.037));
    var echo = LPF.ar(CombC.ar(softened.reverse + (width * 0.45), 1,
        (60 / 116) * [0.75, 1.25], [6, 8]), 2200) * 0.42;
    var roomInput = DelayC.ar(softened + (width * 0.6) + echo, 0.1, 0.025);
    var room = JPverb.ar(roomInput, 12, 0.45, 2.2,
        modDepth: 0.3, modFreq: 0.25, low: 0.3, high: 0.4);
    var cloud = LPF.ar(HPF.ar((room * 1.6).tanh / 1.6, 240), 3600);
    var wet = (width * 0.35) + echo + (cloud * 2.0);
    var fade = EnvGen.kr(Env.asr(0.02, 1, 0), gate, doneAction: 2);
    Out.ar(out, Limiter.ar(LeakDC.ar((dry * 0.18) + (wet * wetLevel)) * amp, 0.8) * fade);
});

~swhVocalPhrase = { |leadIn = 0, maleLevel = 0.34|
    if((maleLevel > 0) and: { File.exists(maleSample).not }) {
        Error("Male vocal sample missing at " ++ maleSample).throw;
    };
    Pproto({
        ~voiceGroup = (type: \group).yield;
        ~words = (type: \allocRead, path: sample).yield;
        if(maleLevel > 0) {
            ~maleWords = (type: \allocRead, path: maleSample).yield;
        };
        ~voiceBus = (type: \audioBus, channels: 2).yield;
        // The effect runs after the sources, with its own cleanup.
        ~voiceEffect = (type: \on, instrument: \swhVocalSungSpace,
            in: ~voiceBus, amp: 1, addAction: 1).yield;
    }, Pseq([
        // Start the pickup bar early so the lead still enters at the requested beat.
        (type: \rest, dur: (leadIn - (4 * beat)).max(0.15)),
        Ppar([
            Pbind(\instrument, \swhVocalSung, \group, Pkey(\voiceGroup),
                \out, Pkey(\voiceBus), \bufnum, Pkey(\words, 1),
                \amp, 0.65, \pan, 0, \dur, Pseq([36]) * beat),
            if(maleLevel > 0) {
                Pbind(\instrument, \swhVocalRasp, \group, Pkey(\voiceGroup),
                    \out, Pkey(\voiceBus), \bufnum, Pkey(\maleWords, 1),
                    \amp, maleLevel, \dur, Pseq([36]) * beat)
            } {
                Pseq([(type: \rest, dur: 36 * beat)])
            }
        ]),
        (type: \rest, dur: tail)
    ]))
};

if(setupOnly) {
    voice.add;
    maleVoice.add;
    effect.add;
} {
    if(oscPath.isNil) {
        ~swhVocalLoading.stop;
        ~swhVocalDemo.stop;
        ~swhVocalLoading = Routine({
            s.bootSync;
            voice.add;
            maleVoice.add;
            effect.add;
            s.sync;
            ~swhVocalDemo = ~swhVocalPhrase.().play(SystemClock);
        }).play(AppClock);
    } {
        voice.add;
        maleVoice.add;
        effect.add;
        score = ~swhVocalPhrase.().asScore(32);
        // Install definitions before the pattern creates its effect node.
        score.score.do { |event| event[0] = event[0] + 0.01 };
        score.add([0, [\d_recv, voice.asBytes]]);
        score.add([0, [\d_recv, maleVoice.asBytes]]);
        score.add([0, [\d_recv, effect.asBytes]]);
        score.sort;
        score.write(oscPath);
        0.exit;
    };
};
)
