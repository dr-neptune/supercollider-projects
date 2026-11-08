// Sparse later returns for the approved Hoshino Hanami / LoveSong DiffSinger voice.
// Load after same-way-home-diffsinger-vocal.scd; the full song schedules these cues.
// Each source has four beats of pickup so consonants can lead the written notes.
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var directory = if(file.isNil) { "tracks/same-way-home/samples".absolutePath } {
    file.absolutePath.dirname.dirname +/+ "samples"
};

SynthDef(\swhSingerReturnSpace, { |in = 0, out = 0, gate = 1, unison = 0|
    var dry = In.ar(in, 2);
    var softened = LPF.ar((dry * 2).tanh / 2, 4400);
    var double = PitchShift.ar(softened.reverse, 0.16, [0.995, 1.005], 0, 0.012);
    var width = DelayC.ar(double, 0.06,
        SinOsc.kr([0.13, 0.17], [0, pi]).range(0.024, 0.037));
    var echo = LPF.ar(CombC.ar(softened.reverse + (width * 0.45), 1,
        (60 / 116) * [0.75, 1.25], [6, 8]), 2200) * 0.42;
    var roomInput = DelayC.ar(softened + (width * 0.6) + echo, 0.1, 0.025);
    var room = JPverb.ar(roomInput, 12, 0.45, 2.2,
        modDepth: 0.3, modFreq: 0.25, low: 0.3, high: 0.4);
    var cloud = LPF.ar(HPF.ar((room * 1.6).tanh / 1.6, 240), 4000);
    var wet = (width * 0.35) + echo + (cloud * 2);
    // A quiet, close unison lends width only to the higher swell phrase.
    var wideVoice = DelayC.ar(PitchShift.ar(dry.reverse, 0.12, [0.998, 1.002]),
        0.05, [0.023, 0.037]) * unison;
    var fade = EnvGen.kr(Env.asr(0.02, 1, 0), gate, doneAction: 2);
    Out.ar(out, Limiter.ar(LeakDC.ar((dry * 0.30) + (wet * 0.40) + wideVoice), 0.8) * fade);
}).add;

// startBeat counts quarter notes from zero; written notes begin four beats later.
~swhSingerReturnCues = [
    (name: \lamp_answer, startBeat: 118, sampleBeats: 17, level: 0.58, unison: 0,
        sample: directory +/+ "same-way-home-lamp-answer.wav"),
    (name: \swell_return, startBeat: 220, sampleBeats: 21.5, level: 0.62, unison: 0.045,
        sample: directory +/+ "same-way-home-swell-return.wav"),
    (name: \door_echo, startBeat: 270, sampleBeats: 9.5, level: 0.43, unison: 0,
        sample: directory +/+ "same-way-home-door-echo.wav")
];
~swhSingerReturnCues.do { |cue|
    if(File.exists(cue.sample).not) { Error("Singer sample missing at " ++ cue.sample).throw };
};

~swhSingerReturn = { |cue|
    Pproto({
        // The song owns and preloads buffers before playback; each phrase owns its effects.
        ~words = cue.buffer.bufnum;
        ~voiceGroup = (type: \group).yield;
        ~voiceBus = (type: \audioBus, channels: 2).yield;
        ~voiceEffect = (type: \on, instrument: \swhSingerReturnSpace,
            in: ~voiceBus, unison: cue.unison, addAction: 1).yield;
    }, Pseq([
        Pbind(\instrument, \swhDiffSingerSung, \group, Pkey(\voiceGroup),
            \out, Pkey(\voiceBus), \bufnum, Pkey(\words),
            \amp, cue.level, \dur, Pseq([cue.sampleBeats * 60 / 116])),
        (type: \rest, dur: 12)
    ]))
};
)
