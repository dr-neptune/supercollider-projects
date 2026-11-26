// Same Way Home. A struck and bowed body, with a close pickup and separate space send.
// Hold includes attack. Release follows hold. Bend is the starting offset in semitones.
(
~swhLampDefinition = SynthDef(\swhBowedLamp, { |out = 0, sendBus = 2, freq = 440,
    hold = 0.65, amp = 0.18, pan = 0, pressure = 0.62, bend = -0.28, attack = 0.085,
    release = 0.22, wet = 0.24, strike = 0.45, bow = 0.85, glide = 0.16,
    vibrato = 0.15, vibDelay = 0.24, vibRate = 4.7|
    var duration = hold.max(0.025);
    var fade = attack.clip(0.008, duration * 0.8);
    var tail = release.max(0.015);
    var weight = Lag.kr(pressure.clip(0, 1), 0.06);
    var friction = LFNoise2.kr(13).range(0.95, 1.06);
    var bowShape = EnvGen.kr(Env([0, 1, 0.83, 0],
        [fade, duration - fade, tail], [2, -1, -3]));
    var envelope = EnvGen.ar(Env([0, 1, 1, 0],
        [0.002, duration - 0.002, tail], [-3, 0, -4]), doneAction: 2);
    var scoop = EnvGen.kr(Env([bend, 0], [glide.clip(0.012, duration)], -3));
    var vibratoFade = EnvGen.kr(Env([0, 0, 1], [vibDelay.max(0), 0.22], [0, 2]));
    var pitch = freq * (scoop + (SinOsc.kr(vibRate) * vibrato * vibratoFade)).midiratio;
    var position = (0.122 - (weight * 0.037)) * LFNoise2.kr(2.3).range(0.94, 1.05);
    var velocity = (0.18 + (weight * 0.52)) * bowShape * friction;
    var bowed = DWGBowed.ar(pitch, velocity, 0.62 + (weight * 0.57),
        1, position, 0.1, 0.65, 27, 0.55, 1.5);
    var soundboard = (BPF.ar(bowed, 460, 0.95) * 0.26)
        + (BPF.ar(bowed, 1280, 0.55) * 0.33)
        + (BPF.ar(bowed, 2190, 0.48) * 0.13);
    var thread = LPF.ar(bowed + soundboard, 2200 + (weight * 1650));
    var hit = Impulse.ar(0);
    var hitPitch = freq * bend.midiratio;
    var modes = Ringz.ar(hit, hitPitch * [1, 1.994, 2.746, 4.116, 5.38],
        [0.26, 0.13, 0.094, 0.055, 0.033]);
    var knock = Mix(modes * [0.46, 0.13, 0.24, 0.075, 0.038]);
    var wire = BPF.ar(PinkNoise.ar, 1900, 0.52) * Decay2.ar(hit, 0.001, 0.026) * 0.16;
    var bowSignal = (thread * 3.2).tanh * bow * bowShape;
    var close = HPF.ar(LeakDC.ar(bowSignal + ((knock + wire) * strike)), 105);
    var signal = Pan2.ar(close * envelope * amp, pan.clip(-1, 1));
    Out.ar(out, signal);
    Out.ar(sendBus, signal * wet);
});
)
