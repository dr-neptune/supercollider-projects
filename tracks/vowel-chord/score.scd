// Open this file, select all and press Ctrl+Enter to hear C major.
// Afterward, try ~vowelChord.([60, 63, 67]).play(SystemClock) for C minor.
(
var chord = [60, 64, 67];  // MIDI notes C4, E4, G4
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var sample = if(file.isNil) { "tracks/vowel-chord/samples/oooh-to-ahhh.wav".absolutePath } {
    file.absolutePath.dirname +/+ "samples/oooh-to-ahhh.wav"
};
var oscPath = "VOWEL_SCORE_OSC".getenv;
var instrument, score;

if(File.exists(sample).not) { Error("Vowel sample missing: " ++ sample).throw };
instrument = SynthDef(\vowelVoice, { |out = 0, bufnum = 0, freq = 330, gate = 1,
        amp = 0.3, pan = 0, sweep = 3.6, from = 0.09, to = 0.84|
    var rootHz = 330;  // Measured sustained pitch of this ElevenLabs take.
    var vowel = Line.kr(from, to, sweep) * BufDur.kr(bufnum);
    var center = vowel.round(1 / rootHz);  // Keep neighboring grains close in phase.
    var tone = TGrains.ar(1, Impulse.ar(freq / 8), bufnum, freq / rootHz,
        center, 24 / freq, 0, 2 / 3, 4);
    var env = EnvGen.kr(Env.asr(0.18, 1, 0.7, -3), gate, doneAction: Done.freeSelf);
    Out.ar(out, Pan2.ar(tone * env * amp, pan));
});

// Each performance owns its sample buffer and frees it after the release.
~vowelChord = { |notes, hold = 4.4|
    Pproto({
        ~voiceSample = (type: \allocRead, path: sample).yield;
    }, Pseq([
        (type: \rest, dur: 0.15),
        Pbind(\instrument, \vowelVoice, \bufnum, Pkey(\voiceSample),
            \midinote, Pseq([notes]), \pan, notes.collect { |n| n.linlin(55, 72, -0.7, 0.7) },
            \amp, 1.2 / notes.size, \sustain, hold, \dur, hold + 0.8)
    ]))
};

if(oscPath.isNil) {
    s.waitForBoot {
        instrument.add;
        s.sync;
        ~vowelDemo.stop;
        ~vowelDemo = ~vowelChord.(chord).play(SystemClock);
    };
} {
    instrument.add;
    score = ~vowelChord.(chord).asScore(5.6);
    score.add([0, [\d_recv, instrument.asBytes]]);
    score.sort;
    score.write(oscPath);
    0.exit;
};
)
