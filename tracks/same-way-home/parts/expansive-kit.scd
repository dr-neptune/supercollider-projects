// Drum instruments and an eight-bar phrase for the expansive-drum listening sketch.
// All sounds use the existing SuperCollider/SC3 runtime; no new sample downloads.
// Each voice has a direct output and a separate room send.
(
SynthDef(\swhExpKick, { |out = 0, roomBus = 0, amp = 0.5, send = 0.14|
    var pitch = 46 + EnvGen.ar(Env([94, 19, 0], [0.007, 0.035], -5));
    var fundamental = SinOsc.ar(pitch, 0.2) * EnvGen.ar(Env.perc(0.001, 0.30, 1, -5));
    var shell = SinOsc.ar(pitch * 2.18) * EnvGen.ar(Env.perc(0.001, 0.065)) * 0.26;
    var head = BPF.ar(PinkNoise.ar, 155, 1.1) * EnvGen.ar(Env.perc(0.001, 0.046)) * 1.8;
    var beater = BPF.ar(WhiteNoise.ar, 2300, 0.65) * EnvGen.ar(Env.perc(0.001, 0.009)) * 0.32;
    var sound = LeakDC.ar(((fundamental + shell + head + beater) * 1.6).tanh / 1.6);
    var stereo = Pan2.ar(sound * amp, 0);
    Line.kr(0, 1, 0.42, doneAction: 2);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhExpSnare, { |out = 0, roomBus = 0, amp = 0.35, send = 0.8, pan = -0.08|
    var bend = EnvGen.ar(Env([1.38, 1.03, 1], [0.004, 0.055], -4));
    var modes = SinOsc.ar([183, 293, 414] * bend, [0, 0.7, 1.4]);
    var heads = Mix(modes * EnvGen.ar(Env.perc(0.001, 0.19, 1, -6)) * [0.65, 0.24, 0.12]);
    var noise = WhiteNoise.ar;
    var wires = (BPF.ar(noise, 2600, 0.9) + (HPF.ar(noise, 4200) * 0.4))
        * EnvGen.ar(Env.perc(0.001, 0.26, 1, -4));
    var crack = BPF.ar(PinkNoise.ar, 1050, 1.2) * EnvGen.ar(Env.perc(0.0008, 0.022)) * 0.7;
    var sound = LeakDC.ar(((heads + wires + crack) * 1.8).tanh / 1.8) * amp;
    var stereo = Pan2.ar(sound, pan);
    Line.kr(0, 1, 0.40, doneAction: 2);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhExpTom, { |out = 0, roomBus = 0, amp = 0.28, send = 0.75, pan = 0, freq = 112|
    var bend = 1 + EnvGen.ar(Env.perc(0.001, 0.06, 0.24, -5));
    var modes = SinOsc.ar(freq * [1, 1.59, 2.14, 2.78] * bend);
    var envelopes = EnvGen.ar(Env.perc(0.001, 0.52, 1, -5))
        * [1, 0.34, 0.18, 0.06];
    var attack = BPF.ar(PinkNoise.ar, 1500, 1) * EnvGen.ar(Env.perc(0.001, 0.025)) * 0.8;
    var sound = LPF.ar((Mix(modes * envelopes) + attack).tanh, 4200) * amp;
    var stereo = Pan2.ar(sound, pan);
    Line.kr(0, 1, 0.68, doneAction: 2);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhExpMetal, { |out = 0, roomBus = 0, amp = 0.11, send = 0.5, pan = 0.4,
    decay = 0.25, opening = 0|
    var noise = WhiteNoise.ar;
    var resonances = Mix(BPF.ar(noise,
        [2740, 3490, 4210, 5570, 6830, 8290, 10430],
        [0.38, 0.30, 0.26, 0.23, 0.22, 0.28, 0.32]));
    var sheen = HPF.ar(PinkNoise.ar, 6200) * 0.75;
    var sound = HPF.ar(resonances + sheen, 2200 - (opening * 800));
    var envelope = EnvGen.ar(Env.perc(0.003, decay, 1, -4), doneAction: 2);
    var stereo = Pan2.ar(LPF.ar(sound, 11800) * envelope * amp, pan);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhExpDrumRoom, { |in = 0, out = 0, amp = 0.44|
    var source = HPF.ar(In.ar(in, 2), 190);
    var predelay = DelayC.ar(source, 0.06, [0.023, 0.029]);
    var early = AllpassC.ar(predelay, 0.08, [0.041, 0.053], 0.27);
    var room = FreeVerb2.ar(early[0], early[1], 1, 0.82, 0.36);
    var tail = LPF.ar(HPF.ar((room * 2.4).tanh / 2.4, 220), 7200);
    var breathing = Compander.ar(tail, source.sum * 0.5, 0.12, 1, 0.55, 0.006, 0.19);
    Out.ar(out, (breathing + (early * 0.35)) * amp);
}).add;

// Event rows: [sixteenth position, instrument, gain, pan, pitch or decay, room send].
// First half is spacious; the middle lifts to a backbeat, then relaxes into the cadence.
~swhExpDrumBars = Array.fill(8, { List.new });
[
    [0, 7, 10], [0, 6, 14], [0, 7, 10], [0, 6, 10, 15],
    [0, 6, 10], [0, 7, 10, 14], [0, 6, 11], [0, 6]
].do { |steps, bar|
    steps.do { |step, index|
        ~swhExpDrumBars[bar].add([step, \swhExpKick, if(index == 0, 0.58, 0.43), 0, 0, 0.12]);
    };
};
[[8], [8], [8], [8], [4,12], [4,12], [8], [8]].do { |steps, bar|
    steps.do { |step|
        ~swhExpDrumBars[bar].add([step + 0.035, \swhExpSnare, 0.43, -0.10, 0, 0.92]);
    };
};
[[15], [7, 12], [5, 15], [7.80, 13], [11], [3, 11], [7, 14], [11]].do { |steps, bar|
    steps.do { |step|
        ~swhExpDrumBars[bar].add([step + 0.015, \swhExpSnare, 0.10, -0.04, 0, 0.48]);
    };
};
8.do { |bar|
    var ride = [0, 3, 6, 8, 11, 14];
    var hat = [2, 6, 10, 14];
    var positions = if([0,2,4,5,6].includes(bar), ride, hat);
    positions.do { |step, index|
        var long = [4,5,6].includes(bar);
        var gain = [0.070, 0.043, 0.057, 0.080, 0.040, 0.057].wrapAt(index);
        var tail = if(long, 0.62, if(step == 14, 0.40, 0.12));
        ~swhExpDrumBars[bar].add([step + if(step == 0, 0, 0.025),
            \swhExpMetal, gain, if(long, 0.42, 0.28), tail, if(long, 0.6, 0.35)]);
    };
};
// Low, dark crash at the two harmonic lifts; no crash on every bar.
[0,4].do { |bar|
    ~swhExpDrumBars[bar].add([0, \swhExpMetal, 0.13, if(bar == 0, -0.60, 0.56), 3.2, 0.75]);
};
// Toms answer the phrase endings, crossing the stereo field toward the floor tom.
[[3,12,174,-0.40,0.19], [3,14,130,0.15,0.23], [3,15.5,98,0.42,0.27],
 [7,12,174,-0.40,0.18], [7,13.5,146,-0.12,0.20],
 [7,14.5,112,0.22,0.24], [7,15.5,87,0.46,0.28]].do { |row|
    ~swhExpDrumBars[row[0]].add([row[1], \swhExpTom, row[4], row[3], row[2], 0.85]);
};
~swhExpDrumBars = ~swhExpDrumBars.collect { |bar| bar.asArray.sort { |a,b| a[0] < b[0] } };
)
