// Hoshino Hanami / Dancing Fae, voiced by Lotte V. OpenUtau 0.1.565, WORLDLINE-R.
// "Take your time. I left the light on." — native English X-SAMPA pronunciation.
// Editable notes: tracks/same-way-home/openutau/same-way-home-hanami.ustx. Four beats of pickup space.
// D4–F4–D4 / A3–E4–D4 at 116 BPM, gentle vibrato and breathiness.
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var directory = if(file.isNil) { "tracks/same-way-home/samples".absolutePath } {
    file.absolutePath.dirname.dirname +/+ "samples"
};
var sample = directory +/+ "same-way-home-hanami.wav";
var setupOnly = ~swhVocalSetupOnly ? false;
var beat = 60 / 116, voice, effect;

if(File.exists(sample).not) { Error("OpenUtau sample missing at " ++ sample).throw };

voice = SynthDef(\swhOpenUtauSung, { |out = 0, bufnum = 0, amp = 0.65|
    var sung = PlayBuf.ar(2, bufnum, BufRateScale.kr(bufnum));
    var body = LPF.ar(HPF.ar(LeakDC.ar(sung), 150), 4800);
    // Hold down sibilants before they excite the long reverb.
    var hiss = Amplitude.kr(HPF.ar(body, 3200).sum, 0.005, 0.12);
    var deEss = (0.07 / (hiss + 0.001)).clip(0.45, 1);
    var smooth = LPF.ar(body, 3200) + (HPF.ar(body, 3200) * deEss);
    var env = EnvGen.kr(Env.linen(0.04, (BufDur.kr(bufnum) - 0.39).max(0), 0.35), doneAction: 2);
    Out.ar(out, (smooth * 1.5).tanh / 1.5 * env * amp);
});

effect = SynthDef(\swhOpenUtauSpace, { |in = 0, out = 0, gate = 1, amp = 1|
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
    var wet = (width * 0.35) + echo + (cloud * 2);
    var fade = EnvGen.kr(Env.asr(0.02, 1, 0), gate, doneAction: 2);
    Out.ar(out, Limiter.ar(LeakDC.ar((dry * 0.16) + (wet * 0.45)) * amp, 0.8) * fade);
});

~swhOpenUtauPhrase = { |leadIn = 0, voiceLevel = 0.65|
    Pproto({
        ~voiceGroup = (type: \group).yield;
        ~words = (type: \allocRead, path: sample).yield;
        ~voiceBus = (type: \audioBus, channels: 2).yield;
        ~voiceEffect = (type: \on, instrument: \swhOpenUtauSpace,
            in: ~voiceBus, amp: 1, addAction: 1).yield;
    }, Pseq([
        (type: \rest, dur: (leadIn - (4 * beat)).max(0.15)),
        Pbind(\instrument, \swhOpenUtauSung, \group, Pkey(\voiceGroup),
            \out, Pkey(\voiceBus), \bufnum, Pkey(\words, 1),
            \amp, voiceLevel, \dur, Pseq([36]) * beat),
        (type: \rest, dur: 12)
    ]))
};

if(setupOnly) {
    voice.add; effect.add;
} {
    ~swhVocalLoading.stop;
    ~swhVocalDemo.stop;
    ~swhVocalLoading = Routine({
        s.bootSync;
        voice.add; effect.add;
        s.sync;
        ~swhVocalDemo = ~swhOpenUtauPhrase.().play(SystemClock);
    }).play(AppClock);
};
)
