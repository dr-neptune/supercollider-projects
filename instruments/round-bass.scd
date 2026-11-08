// Round, monophonic synth bass for the bass/rhythm listening preview.
// Retrigger t_hit and set freq for each note; decay is independent of MIDI note length.
(
SynthDef(\swhRoundBass, { |out = 0, freq = 55, amp = 0, level = 1, velocity = 1,
    t_hit = 0, attack = 0.004, decay = 1.15, pan = 0|
    var hz = Lag.kr(freq, 0.008);
    var envelope = EnvGen.kr(Env.perc(attack, decay, 1, -3), t_hit);
    var strike = EnvGen.kr(Env.perc(0.002, 0.24, 1, -5), t_hit);
    var fundamental = SinOsc.ar(hz) * 0.82;
    var harmonics = (LFTri.ar(hz * 2, 1) * 0.26) + (VarSaw.ar(hz, 0, 0.35) * 0.10);
    var rounded = RLPF.ar(harmonics, 240 + (strike * 1160), 0.7);
    var body = ((fundamental + rounded) * 1.7).tanh * 0.70;
    // A low DC-blocking corner preserves the lowest B-flat fundamental.
    var clean = LeakDC.ar(LPF.ar(body, 2200), 0.9995);
    var stereo = Pan2.ar(clean * envelope * amp * Lag.kr(level, 0.05)
        * velocity.clip(0, 1.2).pow(0.75), pan);
    Out.ar(out, stereo);
    // Keep the deep fundamental dry; only a little upper-body signal enters the room.
    Out.ar(out + 2, HPF.ar(stereo, 200) * 0.025);
}).add;
)
