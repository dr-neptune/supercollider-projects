// Fully synthesized percussion: rubbery pitch bends, noise snaps and FM ticks.
// No recorded drums, sample buffers, or additional engines are used here.
(
SynthDef(\swhCircuitKick, { |out = 0, roomBus = 0, amp = 0.5, pan = 0,
    hold = 0.3, rate = 1, shade = 1, send = 0.1, soft = 0|
    var pitch = (48 * shade) + EnvGen.ar(Env([94, 16, 0], [0.004, 0.036], -6));
    var envelope = EnvGen.ar(Env.perc(0.002, 0.22, 1, -5), doneAction: 2);
    var round = SinOsc.ar(pitch, SinOsc.ar(pitch * 1.51) * 0.18);
    var tick = BPF.ar(PinkNoise.ar, 1900, 0.8) * EnvGen.ar(Env.perc(0.001, 0.008)) * 0.18;
    var sound = ((round * envelope * 1.8).tanh / 1.8) + tick;
    var stereo = Pan2.ar(LeakDC.ar(sound) * amp * 0.78, pan);
    Out.ar(out, stereo);
    Out.ar(roomBus, HPF.ar(stereo, 250) * send);
}).add;

SynthDef(\swhCircuitSnare, { |out = 0, roomBus = 0, amp = 0.45, pan = 0,
    hold = 0.35, rate = 1, shade = 1, send = 0.3, soft = 0|
    var length = (hold * 0.42).clip(0.022, 0.17);
    var bend = EnvGen.ar(Env([1.65, 1.06, 1], [0.006, 0.045], -5));
    var body = SinOsc.ar(176 * rate.abs * shade * bend,
        SinOsc.ar(293 * shade) * EnvGen.ar(Env.perc(0.001, 0.035, 1.2)))
        * EnvGen.ar(Env.perc(0.002, length * 0.8)) * 0.42;
    var noise = WhiteNoise.ar;
    var snap = Mix(BPF.ar(noise, [1900, 4350] * shade, [0.9, 0.7]))
        * EnvGen.ar(Env.perc(0.001, length, 0.72, -5));
    var rattle = BPF.ar(noise * SinOsc.ar(3100 * shade), 2900, 0.9)
        * EnvGen.ar(Env.perc(0.004, length * 0.55)) * 0.13;
    var sound = ((body + snap + rattle) * 1.9).tanh / 1.9;
    var filtered = LPF.ar(sound, 7200 - (soft * 3900));
    var stereo = Pan2.ar(filtered * amp, pan);
    Line.kr(0, 1, length + 0.05, doneAction: 2);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhCircuitGhost, { |out = 0, roomBus = 0, amp = 0.03, pan = 0,
    hold = 0.09, rate = 1, shade = 1, send = 0.06, soft = 1|
    var envelope = EnvGen.ar(Env.perc(0.004, 0.045, 1, -6), doneAction: 2);
    var index = EnvGen.ar(Env.perc(0.001, 0.025, 3.5, -5));
    var pip = SinOsc.ar(610 * shade, SinOsc.ar(937 * shade) * index) * 0.24;
    var dust = BPF.ar(PinkNoise.ar, 2300, 0.8) * 0.3;
    var stereo = Pan2.ar(LPF.ar(pip + dust, 3100) * envelope * amp, pan);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhCircuitHat, { |out = 0, roomBus = 0, amp = 0.14, pan = 0.25,
    hold = 0.1, rate = 1, shade = 1, send = 0.15, soft = 0|
    var length = hold.clip(0.03, 0.3);
    var index = EnvGen.ar(Env.perc(0.0008, length * 0.5, 7, -5));
    var wire = Mix(SinOsc.ar([3971, 6193, 8339] * rate.abs * shade,
        SinOsc.ar([2737, 4573, 7111] * shade) * index)) * 0.075;
    var air = BPF.ar(WhiteNoise.ar, 8100, 0.65) * 0.19;
    var envelope = EnvGen.ar(Env.perc(0.0015, length, 1, -7), doneAction: 2);
    var stereo = Pan2.ar(HPF.ar(LPF.ar(wire + air, 10500), 2900) * envelope * amp, pan);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhCircuitZap, { |out = 0, roomBus = 0, amp = 0.22, pan = 0,
    hold = 0.35, rate = 1, shade = 1, send = 0.25, soft = 0|
    var bend = EnvGen.ar(Env([2.5, 1.05, 1], [0.035, 0.09], -5));
    var pitch = 146.83 * rate.abs * shade * bend;
    var index = EnvGen.ar(Env.perc(0.001, 0.08, 5, -5));
    var sound = SinOsc.ar(pitch, SinOsc.ar(pitch * 1.414) * index);
    var envelope = EnvGen.ar(Env.perc(0.002, hold.clip(0.1, 0.35), 1, -5), doneAction: 2);
    var stereo = Pan2.ar((sound * 1.4).tanh * envelope * amp * 0.5, pan);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhCircuitSpray, { |out = 0, roomBus = 0, amp = 0.2, pan = 0.3,
    hold = 1, rate = 1, shade = 1, send = 0.3, soft = 0|
    var length = (hold * 0.26).clip(0.13, 0.95);
    var envelope = EnvGen.ar(Env.perc(0.005, length, 1, -5), doneAction: 2);
    var fizz = WhiteNoise.ar * SinOsc.ar(4300 * shade);
    var color = XLine.ar(7800, 2600, length);
    var filtered = Mix(BPF.ar(fizz, [3100, 4730, 6890] * shade, 0.7));
    var stereo = Pan2.ar(HPF.ar(LPF.ar(filtered, color), 1600) * envelope * amp * 0.35, pan);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhCircuitSpace, { |in = 0, sendIn = 2, out = 0, amp = 0.92|
    var dry = LPF.ar(HPF.ar(In.ar(in, 2), 34), 10500);
    var rounded = (dry * 1.8).tanh / 1.8;
    var glue = Compander.ar(rounded, rounded.sum * 0.5, 0.14, 1, 0.7, 0.006, 0.1);
    var source = LPF.ar(HPF.ar(In.ar(sendIn, 2), 450), 4800);
    var shimmer = AllpassC.ar(source, 0.04,
        SinOsc.kr([0.13, 0.17], [0, pi]).range(0.009, 0.018), 0.08);
    var echo = LPF.ar(DelayC.ar(source.reverse, 0.3,
        (60 / 116) * [0.25, 0.375]), 2700);
    Out.ar(out, (glue + (shimmer * 0.18) + (echo * 0.10)) * amp);
    Out.ar(out + 4, source * 0.28);
}).add;

~swhCircuitInstruments = (
    kick: \swhCircuitKick, snare: \swhCircuitSnare, ghost: \swhCircuitGhost,
    rim: \swhCircuitGhost, hat: \swhCircuitHat, openhat: \swhCircuitHat,
    tomhi: \swhCircuitZap, tomlo: \swhCircuitZap,
    ride: \swhCircuitHat, crash: \swhCircuitSpray
);

// Rows: sixteenth, articulation, gain, hold seconds, playback rate, pan, start seconds, room send.
~swhBreakEvents = { |style, bar|
    var events = List.new, cycle = bar % 8;
    var walking = style == \walk, bloom = style == \bloom;
    var add = { |step, kind, amp, hold = 0.35, rate = 1, pan = 0, start = 0, send = 0.25|
        events.add([step, kind, amp, hold, rate, pan, start, send]);
    };
    if(walking) {
        [[0,5.5,10], [0,6,9.5,14], [0,7,10], [0,6,11],
            [0,5.5,10,14], [0,6,9.5], [0,7,10,14], [0,6,11]][cycle].do { |step, index|
            add.(step, \kick, if(index == 0, 0.55, 0.43), 0.33, 1, 0, 0, 0.1);
        };
        [4,12].do { |step| add.(step + 0.025, \snare, 0.48, 0.39, 1, -0.08, 0, 0.38) };
        [[3.5,9,15], [2.75,7,11.5], [3,9.5,14], [7,10.5],
            [3.5,7,13.5], [2.5,9,11.5], [3,7,14], [7,10.5]][cycle].do { |step, index|
            add.(step + 0.015, \ghost, [0.035,0.022,0.028].wrapAt(index), 0.09, 1, -0.04, 0, 0.06);
        };
        8.do { |index|
            var step = index * 2, open = (index == 7) and: { [1,5].includes(cycle) };
            add.(step + 0.012, if(open, \openhat, \hat),
                if(index.odd, 0.17, 0.12), if(open, 0.65, 0.115), 1, 0.28, 0, 0.18);
        };
        [3,7,11,15].do { |step, index|
            if((cycle % 2 == 1) or: { index == 1 }) {
                add.(step, \hat, 0.065, 0.075, [1,1.03].wrapAt(index), 0.32, 0, 0.1);
            };
        };
        if(cycle == 0 or: { cycle == 4 }) {
            add.(0, \crash, 0.22, 3.5, 0.97, if(cycle == 0, -0.5, 0.48), 0, 0.38);
        };
        if(cycle == 3) {
            add.(13.5, \tomhi, 0.22, 0.35, 1, -0.3);
            [14.5,15,15.5].do { |step,index|
                add.(step, \snare, [0.065,0.085,0.12][index], 0.058,
                    [1,0.96,1.03][index], -0.10 + (index * 0.08), 0, 0.07);
            };
        };
        if(cycle == 7) {
            add.(13.5, \tomhi, 0.24, 0.40, 1, -0.3);
            add.(14.5, \tomlo, 0.30, 0.50, 1, 0.25);
            add.(15.25, \snare, 0.07, 0.055, -0.95, 0.20, 0.105, 0.06);
            add.(15.75, \rim, 0.09, 0.075, 1.08, -0.2, 0, 0.06);
        };
    } {
        [0, if(bloom, 10, 6)].do { |step,index|
            add.(step, \kick, if(index == 0, 0.50, 0.34), 0.36, 1, 0, 0, 0.1);
        };
        add.(8.03, if(bloom, \snare, \rim), if(bloom, 0.48, 0.24), 0.48, 1, -0.08, 0, 0.43);
        if(bloom) {
            [0,2,4,6,8,10,12,14].do { |step,index|
                add.(step, \ride, if(index.odd, 0.13, 0.10), 0.85, 1, 0.4, 0, 0.32);
            };
            if(bar % 4 == 0) { add.(0, \crash, 0.24, 4, 0.94, -0.45, 0, 0.4) };
            if(bar % 4 == 3) {
                add.(14, \tomhi, 0.22, 0.4, 1, -0.25);
                add.(15, \tomlo, 0.28, 0.5, 1, 0.25);
            };
        } {
            [2,6,10,14].do { |step,index|
                add.(step, \hat, if(index.odd, 0.085, 0.06), 0.13, 1, 0.24, 0, 0.18);
            };
            if(bar % 4 == 3) { add.(15, \ghost, 0.03, 0.09, 1, -0.05, 0, 0.06) };
        };
    };
    events.asArray.sort { |a,b| a[0] < b[0] };
};
)
