// Neon Stairwell — a 30-second effects demo for stereo headphones.
// Select all and press Ctrl+Enter. The Post window names each pass. Ctrl+. stops.
(
s.waitForBoot {
    var bpm = 120, beat = 60 / bpm;
    var echoBeats = [0.75, 0.5];  // Left and right, in beats.
    var roomSize = 0.86;           // 0 is small, 1 is large.
    var driveGain = 32;            // Gain applied before soft clipping.
    var riff, delay, reverb, distortion, passes;

    // A plucked electric key. The second oscillator bends the first one's
    // phase at the attack, so the note starts bright and settles into a sine.
    SynthDef(\stairKey, { |out = 0, freq = 220, gate = 1, amp = 0.18|
        var bite = XLine.kr(1.6, 0.04, 0.18);
        var note = SinOsc.ar(freq, SinOsc.ar(freq * 2) * bite);
        var env = EnvGen.kr(Env.adsr(0.004, 0.16, 0.38, 0.12), gate, doneAction: 2);
        Out.ar(out, Pan2.ar(note * env * amp));
    }).add;

    // Each effect reads two channels from its private bus. XOut crossfades
    // the processed signal onto that bus as the effect starts and stops.
    SynthDef(\stairEcho, { |out = 0, left = 0.375, right = 0.25|
        var dry = In.ar(out, 2);
        var taps = CombC.ar(dry, 2, [left, right], 2.4);
        XOut.ar(out, EnvGate.new(fadeTime: 0.015), dry + (taps * 0.60));
    }).add;

    SynthDef(\stairRoom, { |out = 0, room = 0.86|
        var dry = In.ar(out, 2);
        var space = FreeVerb2.ar(dry[0], dry[1], mix: 0.52, room: room, damp: 0.38);
        XOut.ar(out, EnvGate.new(fadeTime: 0.015), space);
    }).add;

    SynthDef(\stairDrive, { |out = 0, gain = 32|
        var dry = In.ar(out, 2);
        var grit = (dry * gain).tanh * 0.11;  // Trim the level after clipping.
        XOut.ar(out, EnvGate.new(fadeTime: 0.015), grit);
    }).add;
    s.sync;

    // Two bars of notes and a bar of silence for the echoes and reverb tail.
    riff = Pbind(
        \instrument, \stairKey,
        \midinote, Pseq([50, 57, [62, 65, 69], 60, 50, 57, 64, [57, 60, 64], Rest()]),
        \dur,     Pseq([0.75, 0.25, 1.5, 1.5, 0.75, 0.25, 1, 2, 4]),
        \amp,     Pseq([0.22, 0.15, 0.09, 0.17, 0.22, 0.15, 0.18, 0.09, 0]),
        \legato, 0.58,
        \stretch, beat  // SystemClock counts seconds. This sets the tempo for this riff.
    );

    // Pfxb gives each effect a private stereo bus and releases it after the riff.
    delay = { |music| Pfxb(music, \stairEcho, \left, echoBeats[0] * beat, \right, echoBeats[1] * beat) };
    reverb = { |music| Pfxb(music, \stairRoom, \room, roomSize) };
    distortion = { |music| Pfxb(music, \stairDrive, \gain, driveGain) };

    passes = [
        ["Dry", riff],
        ["Stereo delay", delay.(riff)],
        ["Reverb", reverb.(riff)],
        ["Distortion", distortion.(riff)],
        ["Full chain: distortion -> delay -> reverb", reverb.(delay.(distortion.(riff)))]
    ];
    ~neonStairwell.stop;
    ~neonStairwell = Pseq(passes.collect { |pass|
        Plazy { pass[0].postln; pass[1] }
    }).play(SystemClock, quant: 0);
};
)
