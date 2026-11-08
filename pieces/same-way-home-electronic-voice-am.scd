// Same Way Home — audio-rate amplitude modulation audition.
// Positive gain modulation retains each carrier and creates upper/lower sidebands.
// The pitched envelope, analog/body layer and spatial processing match the preferred FM voice.
// The note envelope retains a quick attack and allows the original notes to overlap.
(
SynthDef(\swhElectronicNote, { |out, freq = 220, hold = 0.5, velocity = 0.7, color = 0|
    var decay = (hold * 0.5).min(0.30);
    var env = EnvGen.kr(Env([0, 1, 0.64, 0.64, 0],
        [0.008, decay, (hold - decay - 0.008).max(0.01), 0.72], [-3, -3, 0, -4]), doneAction: 2);
    var movement = EnvGen.kr(Env([2.5, 0.72, 0.42], [0.19, hold + 0.55], [-3, -2]));
    var depth = ((movement / 2.5) * 0.37 + 0.50).clip(0.45, 0.92) * (1 - (color * 0.25));
    var carrierA = SinOsc.ar(freq * [0.9985, 1.0015]);
    var carrierB = SinOsc.ar(freq * [0.9985, 1.0015]);
    // These modulators stay above zero: this is AM with a carrier, rather than ring modulation.
    var gainA = 1 + (SinOsc.ar(freq * 1.501) * depth);
    var gainB = 1 + (SinOsc.ar(freq * 3.001) * depth * 0.75);
    var am = (carrierA * gainA * 0.70) + (carrierB * gainB * 0.30);
    var analog = Saw.ar(freq * [0.995, 1.005]) * 0.22;
    var body = SinOsc.ar(freq * 0.5) * 0.10;
    var filter = (freq * (movement * 3.2 + 3) + 550).clip(450, 7800);
    var signal = RLPF.ar((am * 0.72) + analog + body, filter, 0.48);
    signal = (signal * 1.45).tanh / 1.45;
    Out.ar(out, signal * env * velocity.pow(1.3) * 0.40);
}).add;

// A persistent mixer keeps section-level gain automation separate from note tails.
SynthDef(\swhElectronicChannel, { |in, out, amp = 0, pan = 0, send = 0.28,
    stringSend = 0.32, reverseSend = 0.18, drive = 1.6, cutoff = 6500,
    lowBoost = 0, midBoost = 0, midFreq = 700, phaserMix = 0,
    tremRate = 3.86, tremDepth = 0.06, tremPhase = 0, shaped = 0, t_note = 0,
    tapOut = 0, tap = 0, gain = 1|
    var raw = In.ar(in, 2);
    var signal = LPF.ar(HPF.ar(raw, 55), cutoff);
    var tremolo = SinOsc.kr(tremRate, tremPhase).range(1 - tremDepth, 1);
    signal = (signal * drive).tanh / drive.sqrt;
    signal = Balance2.ar(signal[0], signal[1], pan) * Lag.kr(amp, 0.08) * tremolo * gain;
    Out.ar(out, signal);
    Out.ar(out + 2, signal * send);
    Out.ar(out + 4, signal * stringSend);
    Out.ar(out + 6, signal * reverseSend);
    Out.ar(tapOut, signal * tap);
}).add;
)
