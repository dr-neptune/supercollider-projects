// Copper Current — SuperCollider + the Bjorklund Quark.
// In the IDE, select all and press Ctrl+Enter. Ctrl+. stops playback.
(
var bpm = 112, bassHits = 5, beat = 60 / bpm;
var roots = [38, 34, 41, 36];  // D, Bb, F, C
var voicings = [[53, 57, 60, 64], [53, 57, 60, 62], [52, 55, 57, 60], [52, 55, 58, 62]];
var defs, bass, copper, chords, lead, kick, rim, shaker, sections, coda, piece;
var oscPath = "COPPER_SCORE_OSC".getenv;

defs = [
    SynthDef(\ccBass, { |out = 0, freq = 80, amp = 0.2, gate = 1|
        var env = EnvGen.kr(Env.adsr(0.006, 0.12, 0.56, 0.08), gate, doneAction: 2);
        var cutoff = XLine.kr(1600, 220, 0.18);
        var body = SinOsc.ar(freq) + (LPF.ar(Saw.ar(freq), cutoff) * 0.65);
        Out.ar(out, Pan2.ar((body * 1.3).tanh * env * amp));
    }),
    SynthDef(\ccCopper, { |out = 0, freq = 440, amp = 0.12, pan = 0|
        var strike = EnvGen.ar(Env.perc(0.002, 0.45));
        var ring = SinOsc.ar(freq, SinOsc.ar(freq * 2.73) * strike * 3);
        var dry = Pan2.ar(ring * strike * amp, pan);
        var echo = CombL.ar(dry.reverse, 0.5, [0.268, 0.402], 1.25);
        Line.kr(1, 0, 2.0, doneAction: 2);
        Out.ar(out, dry + (echo * 0.28));
    }),
    SynthDef(\ccReed, { |out = 0, freq = 220, amp = 0.1, gate = 1, pan = 0, attack = 0.1, cutoff = 1800|
        var env = EnvGen.kr(Env.adsr(attack, 0.27, 0.7, 0.55), gate, doneAction: 2);
        var vibrato = SinOsc.kr(4.6, 0, 0.003, 1);
        var body = VarSaw.ar(freq * vibrato * [0.998, 1.002], [0.0, 0.23], 0.38);
        var tone = LPF.ar(body, cutoff) * env * amp;
        Out.ar(out, Balance2.ar(tone[0], tone[1], pan));
    }),
    SynthDef(\ccKick, { |out = 0, amp = 0.32|
        var pitch = XLine.ar(145, 47, 0.045);
        var env = EnvGen.ar(Env.perc(0.002, 0.27), doneAction: 2);
        Out.ar(out, Pan2.ar(SinOsc.ar(pitch) * env * amp));
    }),
    SynthDef(\ccTick, { |out = 0, freq = 6800, tail = 0.05, amp = 0.14, pan = 0|
        var env = EnvGen.ar(Env.perc(0.001, tail), doneAction: 2);
        // Hashing a sample counter gives the tick the same noisy attack on each render.
        var noise = BPF.ar(Hasher.ar(Phasor.ar(0, 1, 0, 65536) + freq), freq, 0.75);
        var shell = SinOsc.ar(430, 0, 0.17) * EnvGen.ar(Env.perc(0.001, 0.024));
        Out.ar(out, Pan2.ar((noise + shell) * env * amp, pan));
    })
];

// Each Pbjorklund2 emits the gaps between hits. Sixteen sixteenths and eight
// eighths both fill one bar, so the two lines meet again on every downbeat.
bass = Pseq(roots.collect { |root|
    Pbind(\instrument, \ccBass,
        \dur, Pbjorklund2(bassHits, 16, 1) / 4,
        \midinote, Pseq(root + [0, 0, 7, 12, 7], inf),
        \amp, Pseq([0.26, 0.17, 0.22, 0.19, 0.20], inf), \legato, 0.63)
});
copper = Pseq(voicings.collect { |chord|
    Pbind(\instrument, \ccCopper,
        \dur, Pbjorklund2(3, 8, 1) / 2,
        \midinote, Pseq(chord[[1, 3, 2]] + 12),
        \pan, Pseq([-0.44, 0.43, -0.14]), \amp, 0.15)
});

chords = Pbind(\instrument, \ccReed, \midinote, Pseq(voicings),
    \dur, 4, \attack, 0.33, \legato, 0.88, \cutoff, 1000, \amp, 0.047);
lead = Pbind(\instrument, \ccReed,
    \midinote, Pseq([Rest(), 76, 74, 69, 72, 74, 77, 76, Rest(), 79, 76, 72]),
    \dur, Pseq([0.75, 0.75, 1.5, 1, 1.5, 0.5, 2, 2.5, 0.5, 1, 2.5, 1.5]),
    \legato, 0.78, \attack, 0.055, \cutoff, 2300, \amp, 0.15, \pan, 0.14);
kick = Pbind(\instrument, \ccKick, \dur, Pseq([1.5, 1.5, 1, 2, 2], 2));
rim = Pbind(\instrument, \ccTick, \dur, Pseq([Rest(1), 1], 8),
    \freq, 1850, \tail, 0.13, \amp, 0.25, \pan, -0.14);
shaker = Pbind(\instrument, \ccTick, \dur, Pseq([0.5], 32),
    \amp, Pseq([0.08, 0.15, 0.07, 0.13], inf), \pan, 0.46);

sections = [
    Ppar([copper, chords]),
    Ppar([copper, bass, kick, shaker]),
    Ppar([copper, bass, chords, lead, kick, rim, shaker]),
    Ppar([chords, lead]),
    Ppar([copper, bass, chords, lead, kick, rim, shaker]),
    Ppar([copper, bass, chords])
];
coda = Pbind(\instrument, \ccReed, \midinote, Pseq([[38, 53, 57, 64]]),
    \dur, 4, \legato, 0.76, \attack, 0.12, \cutoff, 1250, \amp, 0.067);
piece = Pseq(sections ++ [coda]);

if(oscPath.isNil) {
    s.waitForBoot {
        defs.do { |def| def.add };
        s.sync;
        ~copperCurrent.stop;
        ~copperCurrent = piece.play(SystemClock, (stretch: beat), quant: 0);
    };
} {
    // The flake renders the same notes offline with two extra seconds for tails.
    var score, duration = (((sections.size * 16) + 4) * beat) + 2;
    defs.do { |def| def.add };
    score = piece.asScore(duration, 0.03, (stretch: beat));
    defs.do { |def| score.add([0, [\d_recv, def.asBytes]]) };
    score.sort;
    score.write(oscPath);
    0.exit;
};
)
