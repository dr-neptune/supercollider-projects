// Returns a stereo SynthDef. Set freq in Hz for per-note tuning and use gate for release.
// Pressure sets the attack at note-on and shapes the held bow. Morph moves
// from a resonant string to a folded reed. Motion sets the depth of drift and rasp.
(
SynthDef(\faultGardenVoice, { |out = 0, freq = 110, gate = 1, amp = 0.17,
    pressure = 0.60, morph = 0.30, motion = 0.30, glide = 0.16,
    pan = 0, attack = 0.17, release = 0.92|
    var seed = NamedControl.ir(\seed, 3201);
    var touch, color, driftDepth, wander, vibrato, cents, pitch, onset, envelope;
    var core, sub, bowSpeed, scrape, bow, modes, resonators, strings;
    var modRatio, modIndex, phase, reed, foldDrive, edge, cut, signal;

    // Distinct seeds in the same chord get distinct generators on the default server.
    RandID.ir(1 + (seed % 63));
    RandSeed.ir(1, seed);
    touch = Lag.kr(pressure.clip(0, 1), 0.075);
    color = Lag.kr(morph.clip(0, 1), 0.12);
    driftDepth = Lag.kr(motion.clip(0, 1), 0.13);

    wander = LFNoise2.kr(Rand(0.62, 1.6));
    vibrato = SinOsc.kr(Rand(3.7, 5.2), Rand(0, 2pi));
    cents = (wander * (2 + (driftDepth * 13)))
        + (vibrato * touch * (1 + (driftDepth * 17)));
    pitch = Lag3.kr(freq.clip(24, 3200), glide.clip(0.004, 4)) * (cents / 100).midiratio;

    onset = Decay2.kr(Impulse.kr(0), 0.012, 0.24);
    envelope = EnvGen.ar(Env.asr(
        attack.clip(0.006, 8) * (1.42 - (pressure.clip(0, 1) * 0.79)),
        1, release.clip(0.03, 12), [-2, -4]), gate, doneAction: Done.freeSelf);

    // A phase-coupled fundamental and a lower octave keep the center solid.
    core = SinOsc.ar(pitch, SinOsc.ar(pitch * 2, 0, 0.14 + (touch * 0.37)));
    sub = SinOsc.ar(pitch * 0.5) * pitch.linlin(80, 220, 0.24, 0.025);
    core = ((core * 0.56) + sub) * (1 - (color * 0.32));

    // The same breath excites six modes. Pressure opens their bandwidth and
    // brings an irregular scrape into the upper modes.
    bowSpeed = (0.33 - (touch * 0.18)) + (wander * driftDepth * 0.048);
    scrape = HPF.ar(PinkNoise.ar, 170);
    bow = VarSaw.ar(pitch * [0.996, 1.004], [0, 0.41], bowSpeed) * 0.51;
    bow = bow + (scrape * (0.15 + (touch * 0.31) + (onset * 0.38)));
    modes = [1, 2, 3.006, 4.07, 5.35, 7.12];
    resonators = Mix.fill(modes.size, { |i|
        var center = (pitch * modes[i] * [0.995, 1.005]).clip(25, 14500);
        var width = (0.035 + ((i / 5) * 0.041)) * (0.77 + (touch * 0.8));
        Resonz.ar(bow, center, width) * [0.83, 1.9, 1.4, 1.18, 0.9, 0.76][i]
    });
    strings = (resonators * 0.81) + (bow * 0.18);

    // The reed starts mostly harmonic. At the far end the FM ratio bends
    // away from that relationship and pressure pushes the wave into folding.
    modRatio = 2 + (color.squared * (0.19 + (driftDepth * 0.30)));
    modIndex = (0.20 + (touch * 1.8) + (onset * 0.52)) * (0.72 + (color * 0.7));
    phase = SinOsc.ar(pitch * modRatio, [0, 1.08], modIndex);
    reed = SinOsc.ar(pitch * [0.999, 1.001], phase);
    foldDrive = 0.76 + (color.squared * (0.72 + (touch * 1.26)));
    reed = (reed * foldDrive).fold2(1) * 0.64;
    edge = BPF.ar(scrape, (pitch * 10 + 850).clip(650, 7800), 0.72)
        * (0.1 + (driftDepth * touch * (0.46 + (wander * 0.28))));

    signal = core + XFade2.ar(strings, reed, (color * 2) - 1) + edge;
    cut = (620 + (pitch * (5 + (color * 8))) + (touch.squared * 3800)).clip(500, 11600);
    signal = HPF.ar(LPF.ar((signal * 1.35).tanh, cut), 24);
    signal = signal * envelope * amp * touch.linlin(0, 1, 0.29, 1);
    OffsetOut.ar(out, Balance2.ar(signal[0], signal[1], Lag.kr(pan.clip(-1, 1), 0.15)));
})
)
