// Recessed electronic kit: soft ghost taps beneath clear backbeats and shared ambience.
// Virtuosity Drums (Versilian Studios / Karoryfer, CC0) through native SC buffers.
// The pinned flake prepares close/overhead/room mixes; each performance owns its buffers.
(
~swhLoadBreaks = { |server, bank|
    var root = "SWH_DRUMS".getenv;
    if(root.isNil) { Error("Restart through bin/sclang to load the Virtuosity drum library.").throw };
    (root +/+ "kit/index.scd").load;
    ~swhDrumFiles.keysValuesDo { |key, paths|
        bank[key] = paths.collect { |path| Buffer.read(server, path) };
    };
    server.sync;
};

SynthDef(\swhBreakHit, { |out = 0, roomBus = 0, bufnum = 0, amp = 0.3, pan = 0,
    hold = 0.35, rate = 1, start = 0, send = 0.25, cutoff = 14500, sub = 0, shell = 0, soft = 0|
    var sample = PlayBuf.ar(2, bufnum, BufRateScale.kr(bufnum) * rate,
        startPos: start * BufSampleRate.kr(bufnum));
    var body = LPF.ar(HPF.ar(LeakDC.ar(sample), 45), cutoff);
    var kickPitch = 49 + EnvGen.ar(Env([95, 18, 0], [0.005, 0.032], -6));
    var kickTone = (SinOsc.ar(kickPitch) + (SinOsc.ar(kickPitch * 2.01) * 0.14))
        * EnvGen.ar(Env.perc(0.001, 0.23, 1, -5));
    var kick = ((kickTone * 1.8).tanh * 0.62) + (LPF.ar(body, 2200) * 0.22);
    var snarePitch = 172 + EnvGen.ar(Env.perc(0.001, 0.027, 48, -4));
    var shellTone = (SinOsc.ar(snarePitch) + (SinOsc.ar(snarePitch * 1.79) * 0.3))
        * EnvGen.ar(Env.perc(0.001, 0.17, 0.62, -5));
    var noise = WhiteNoise.ar;
    var snap = Mix(BPF.ar(noise, [1750, 3600], [0.85, 0.75]))
        * EnvGen.ar(Env.perc(0.001, 0.14, 0.78, -4));
    var snare = LPF.ar(((shellTone + snap) * 2.4).tanh * 0.57, 8200) + (body * 0.25);
    var voiced = Select.ar(sub > 0, [Select.ar(shell > 0, [body, snare]), kick]);
    var mellow = Select.ar(soft, [voiced, LPF.ar(voiced, 3200)]);
    var envelope = EnvGen.ar(Env.linen(0.001 + (soft * 0.003), hold, 0.018), doneAction: 2);
    var stereo = Balance2.ar(mellow[0], mellow[1], pan) * envelope * amp
        * Select.kr(sub > 0, [1, 0.8]);
    Out.ar(out, stereo);
    Out.ar(roomBus, stereo * send);
}).add;

SynthDef(\swhBreakRoom, { |in = 0, sendIn = 2, out = 0, amp = 0.92|
    var dry = HPF.ar(In.ar(in, 2), 34);
    var body = BPeakEQ.ar(dry, 185, 0.85, 2);
    var clear = BPeakEQ.ar(body, 380, 0.8, -1.2);
    var rounded = LPF.ar(BHiShelf.ar(clear, 4700, 0.8, -3), 9800);
    var saturated = (rounded * 1.7).tanh / 1.7;
    var glued = Compander.ar(saturated, saturated.sum * 0.5,
        0.12, 1, 0.58, 0.008, 0.12);
    var source = HPF.ar(In.ar(sendIn, 2), 280);
    var input = DelayC.ar(source, 0.05, [0.018, 0.024]);
    var room = FreeVerb2.ar(input[0], input[1], 1, 0.68, 0.6);
    var ducked = Compander.ar(LPF.ar(room, 4200), dry.sum * 0.5,
        0.1, 1, 0.55, 0.005, 0.16);
    var earlyEcho = LPF.ar(DelayC.ar(HPF.ar(source, 700).reverse, 0.3,
        (60 / 116) * [0.25, 0.375]), 2800);
    Out.ar(out, (glued + (ducked * 0.50) + (earlyEcho * 0.10)) * amp);
    // A small, dark send joins the guitars' existing long reverb.
    Out.ar(out + 4, LPF.ar(HPF.ar(source, 650), 4200) * 0.32);
}).add;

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
