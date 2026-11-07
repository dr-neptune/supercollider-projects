// Afterglow — open in SuperCollider, select all, and press Ctrl+Enter.
// Ctrl+. stops playback. Edit the score and run it again to restart.
(
s.waitForBoot {
    var bpm = 96;
    var transpose = 0;  // Semitones; try 5 to move the whole band up a fourth.
    var roots = [36, 32, 39, 34];  // C, Ab, Eb, Bb
    var voicings = [
        [60, 63, 67, 70],  // Cm7
        [60, 63, 67, 68],  // Abmaj7
        [58, 62, 63, 67],  // Ebmaj7
        [58, 62, 65, 67]   // Bb6
    ];
    var chords, bass, kick, snare, hats, melody, ending, song;

    // INSTRUMENTS. The keys start bright, then soften as the overtone fades.
    SynthDef(\agKeys, { |out = 0, freq = 440, amp = 0.1, gate = 1, pan = 0|
        var env = EnvGen.kr(Env.adsr(0.012, 0.35, 0.55, 0.45), gate, doneAction: 2);
        var bell = SinOsc.ar(freq * 2.01) * XLine.kr(0.45, 0.01, 0.45);
        var tone = SinOsc.ar(freq) + bell + (SinOsc.ar(freq * 1.003) * 0.25);
        Out.ar(out, Pan2.ar(tone * env * amp, pan));
    }).add;

    SynthDef(\agBass, { |out = 0, freq = 110, amp = 0.15, gate = 1|
        var env = EnvGen.kr(Env.adsr(0.008, 0.12, 0.6, 0.09), gate, doneAction: 2);
        var tone = SinOsc.ar(freq) + (LPF.ar(Saw.ar(freq), freq * 4) * 0.35);
        Out.ar(out, Pan2.ar(tone * env * amp));
    }).add;

    SynthDef(\agKick, { |out = 0, amp = 0.26|
        var pitch = XLine.kr(135, 46, 0.055);
        var env = EnvGen.kr(Env.perc(0.002, 0.28), doneAction: 2);
        Out.ar(out, Pan2.ar(SinOsc.ar(pitch) * env * amp));
    }).add;

    // One noise instrument does two jobs: short, high hats and a lower, longer snare.
    SynthDef(\agNoise, { |out = 0, freq = 7000, tail = 0.06, amp = 0.1, pan = 0|
        var env = EnvGen.kr(Env.perc(0.002, tail), doneAction: 2);
        var noise = BPF.ar(WhiteNoise.ar, freq, 0.7);
        Out.ar(out, Pan2.ar(noise * env * amp, pan));
    }).add;
    s.sync;

    // PARTS. Each pattern lasts four bars. A note array plays as a chord.
    chords = Pbind(\instrument, \agKeys,
        \midinote, Pseq(voicings), \dur, 4, \legato, 0.86, \amp, 0.052, \pan, -0.22);
    bass = Pbind(\instrument, \agBass,
        \midinote, Pseq(roots.collect { |root| Pseq([root, root + 12, root + 7]) }),
        \dur, Pseq([1.5, 0.5, 2], 4), \legato, 0.68, \amp, 0.18);

    kick = Pbind(\instrument, \agKick, \dur, Pseq([1.5, 1, 1.5], 4));
    snare = Pbind(\instrument, \agNoise, \dur, Pseq([Rest(1), 1], 8),
        \freq, 1850, \tail, 0.17, \amp, 0.23);
    hats = Pbind(\instrument, \agNoise, \dur, Pseq([0.5], 32),
        \amp, Pseq([0.06, 0.13, 0.08, 0.11], inf), \pan, 0.32);

    melody = Pbind(\instrument, \agKeys,
        \midinote, Pseq([
            Rest(), 79, 82, 75,   Rest(), 79, 77, 75,
            Rest(), 79, 82, 86,   Rest(), 84, 82, 77
        ]),
        \dur, Pseq([0.5, 1, 0.5, 2], 4), \legato, 0.72, \amp, 0.10, \pan, 0.20);
    ending = Pbind(\instrument, \agKeys,
        \midinote, Pseq([[48, 60, 63, 67, 74]]), \dur, 3, \amp, 0.065);

    // ARRANGEMENT. Ppar layers parts; Pseq plays the sections from top to bottom.
    song = Pseq([
        Ppar([chords, hats]),
        Ppar([chords, hats, bass, kick, snare]),
        Ppar([chords, hats, bass, kick, snare, melody]),
        Ppar([chords, bass, melody]),
        ending
    ]);

    ~afterglow.stop;  // Re-running starts a fresh performance.
    TempoClock.default.tempo = bpm / 60;
    ~afterglow = Pbindf(song, \ctranspose, transpose).play(quant: 0);
};
)
