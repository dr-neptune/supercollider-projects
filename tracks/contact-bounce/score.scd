// Contact Bounce | 12-bar intro | 116 BPM
// SC3 plugins required. Open with nix develop -c pw-jack scide tracks/contact-bounce/score.scd
// Evaluate the whole file to play. Ctrl+. stops it early.
(
s.waitForBoot {
    var bpm = 116, tick = 60 / bpm / 4;
    var delayMix = 0.36, reverbMix = 0.40;  // Echo and reverb on the pitched riff.
    var stutterMix = 0.85, roomMix = 0.65;  // Contact stutter and snare room.
    var knock, answer, drag, pickup, cutoff, bars;
    var riffBus, riffGroup, riffSpace;

    // Double-tracked baritone strings. Each side has its own pick and tuning.
    SynthDef(\cbStrings, { |out = 0, freq = 73.4, hold = 0.12, amp = 0.21|
        var strings = [0.998, 1.002].collect { |tuning|
            var pick = LPF.ar(WhiteNoise.ar, Rand(2800, 4200))
                * EnvGen.ar(Env.perc(0.0005, 0.012));
            var period = (freq * tuning).reciprocal;
            var position = Rand(0.12, 0.22);
            var root = DWGPluckedStiff.ar(freq * tuning, 0.5, 1, position,
                c1: 0.6, c3: 24, inp: pick * 0.45, fB: 7);
            var fifth = DWGPluckedStiff.ar(freq * tuning * 1.498, 0.5, 1, position,
                c1: 0.8, c3: 32, inp: pick * 0.35, fB: 9);
            var wood = root + (fifth * 0.62);
            var pickup = wood - (DelayC.ar(wood, 0.02, period * 0.18) * 0.65);
            var body = pickup + (BPF.ar(pickup, 240, 0.65) * 0.35);
            var ampTone = (HPF.ar(body, 65) * 3.4).tanh;
            LPF.ar(ampTone, 3400) + (BPF.ar(ampTone, 1250, 0.7) * 0.18)
        };
        var fret = Trig1.ar(Impulse.ar(0), hold + 0.002);
        var mute = EnvGen.ar(Env.adsr(0.002, 0.22, 0.72, 0.21, curve: -5), fret, doneAction: 2);
        Out.ar(out, LeakDC.ar(strings) * mute * amp);
    }).add;

    // A damped bass string, with a brief scrape where the finger meets the fret.
    SynthDef(\cbBass, { |out = 0, freq = 37, hold = 0.12, amp = 0.18|
        var env = EnvGen.ar(Env.linen(0.005, hold, 0.045), doneAction: 2);
        var finger = LPF.ar(WhiteNoise.ar, 1400);
        var excitation = finger * EnvGen.ar(Env.perc(0.002, 0.024));
        var string = DWGPluckedStiff.ar(freq, 0.5, 1, 0.18,
            c1: 0.8, c3: 55, inp: excitation * 0.4, fB: 2);
        var scrape = BPF.ar(finger, 1700, 0.5) * EnvGen.ar(Env.perc(0.001, 0.024));
        var pickup = LPF.ar(string * 2.8, XLine.kr(1600, 450, 0.22));
        var body = pickup + (SinOsc.ar(freq) * 0.42) + (scrape * 0.18);
        Out.ar(out, Pan2.ar(LeakDC.ar((body * 1.5).tanh) * env * amp));
    }).add;

    // MDA piano with a small bank of prepared-string resonances.
    SynthDef(\cbContact, { |out = 0, freq = 580, amp = 0.16, pan = 0, gap = 0.046, tick = 0.13, stutter = 0|
        var hammer = LPF.ar(WhiteNoise.ar, 5200) * EnvGen.ar(Env.perc(0.0005, 0.006));
        var modes = DynKlank.ar(Ref([
            [1, 1.004, 2.01, 2.022, 3.03, 4.08, 5.11, 7.23],
            [1, 0.4, 0.42, 0.22, 0.20, 0.12, 0.07, 0.03],
            [1.2, 0.9, 0.6, 0.52, 0.35, 0.24, 0.18, 0.10]
        ]), hammer * 0.10, freqscale: freq * 0.5);
        var piano = Mix(MdaPiano.ar(freq * 0.5, vel: 94, decay: 0.75, release: 0.65,
            hard: 0.55, muffle: 0.42, stereo: 0.15, random: 0.08, stretch: 0.05)) * 0.5;
        var shape = Env([0, 1, 0.42, 0], [0.001, 0.14, 0.19], [-4, -2, -3]);
        var felt = LPF.ar(piano + (modes * 0.15), XLine.kr(5800, 2200, 0.30));
        var tap = LeakDC.ar((felt * 1.6).tanh) * EnvGen.ar(shape);
        var bounce = DelayC.ar(tap, 0.12, gap) * 0.45;
        var dry = Pan2.ar(tap, pan) + Pan2.ar(bounce, pan.neg);
        // Three repeats close in on each other, alternating sides and getting darker.
        var repeats = DelayC.ar(tap, tick * 2.25, tick * [1, 1.75, 2.25]);
        var flicker = Mix(Pan2.ar(LPF.ar(repeats, [4600, 3000, 1900]),
            [0.78, -0.78, 0.45], [0.84, 0.62, 0.46]));
        Line.kr(0, 1, shape.duration + (tick * 2.25).max(gap) + 0.01, doneAction: 2);
        Out.ar(out, (dry + (flicker * stutter)) * amp);
    }).add;

    SynthDef(\cbRiffSpace, { |in, out = 0, tick = 0.13, delayMix = 0.36, reverbMix = 0.40, gate = 1|
        var dry = In.ar(in, 2);
        var send = LPF.ar(HPF.ar(dry, 210), 2800);
        // An eighth on the left, a dotted eighth on the right. The repeats feed the room.
        var times = tick * [2, 3];
        var echoes = CombL.ar(send.reverse, times, times, times * 4.5) * delayMix;
        var roomIn = send + echoes;
        var room = FreeVerb2.ar(roomIn[0], roomIn[1], 1, 0.68, 0.62);
        // Release the whole riff group together, including any echo still ringing.
        var fade = EnvGen.kr(Env.asr(0.001, 1, 0.68, -3), gate, doneAction: Done.freeGroup);
        Out.ar(out, (dry + echoes + (room * reverbMix)) * fade);
    }).add;

    SynthDef(\cbKick, { |out = 0, amp = 0.52|
        var pitch = 49 + EnvGen.ar(Env([116, 23, 0], [0.012, 0.085], -5));
        var beater = BPF.ar(WhiteNoise.ar, 2800, 0.7) * EnvGen.ar(Env.perc(0.001, 0.018));
        var env = EnvGen.ar(Env.perc(0.001, 0.23), doneAction: 2);
        Out.ar(out, Pan2.ar(((SinOsc.ar(pitch) + (beater * 0.48)) * 1.6).tanh * env * amp));
    }).add;

    SynthDef(\cbSnare, { |out = 0, amp = 0.36, room = 0|
        var pitch = XLine.ar(275, 172, 0.045);
        var head = (SinOsc.ar(pitch) + (SinOsc.ar(pitch * 1.56) * 0.45))
            * EnvGen.ar(Env.perc(0.001, 0.12));
        var wires = HPF.ar(WhiteNoise.ar, 1250) * EnvGen.ar(Env.perc(0.002, 0.16));
        var hit = ((head + (wires * 1.3)) * 1.7).tanh;
        var walls = DelayC.ar(hit, 0.04, [0.014, 0.023]) * 0.14;
        var reflections = HPF.ar(FreeVerb2.ar(hit, hit, 1, 0.55, 0.48), 260);
        var gate = EnvGen.ar(Env.linen(0.008, 0.115, 0.024));
        var gatedRoom = (reflections * 3.2).tanh * gate * room;
        Line.kr(0, 1, 0.2, doneAction: 2);
        Out.ar(out, (Pan2.ar(hit, -0.08) + walls + gatedRoom) * amp);
    }).add;

    SynthDef(\cbHat, { |out = 0, amp = 0.12, tail = 0.048|
        var strike = WhiteNoise.ar;
        var metal = Mix(BPF.ar(strike, [4310, 5870, 7310, 9460], 0.16));
        var edge = HPF.ar(strike * 0.55, 6800) + (metal * 0.45);
        var env = EnvGen.ar(Env.perc(0.001, tail), doneAction: 2);
        Out.ar(out, Pan2.ar(edge * env * amp, 0.35));
    }).add;
    s.sync;

    // [Sixteenth, MIDI note, length in sixteenths]. The D pedal keeps
    // interrupting the climb to Eb and Ab. Leave air after the long notes.
    knock  = [[0,38,1.7], [3,38,0.6], [6,39,1.6], [10,38,0.7], [12,44,2.5]];
    answer = [[0,38,1.7], [3,38,0.6], [6,39,1.6], [10,43,1.8], [14,41,0.7], [15,39,0.6]];
    drag   = [[0,38,4.5], [6,39,0.8], [8,44,3.4], [13,43,1.5]];
    pickup = [[0,38,2.2], [6,39,1.2], [12,43,0.7], [14,41,0.6], [15,39,0.5]];
    cutoff = [[0,38,2.5], [6,39,0.7], [8,38,0.7]];

    // Each drum string spans one bar. X is an accent, x a softer hit,
    // g a ghost note, and o an open hat. Numbers set string and contact levels.
    // An optional final number marks the sixteenth that throws a stereo stutter.
    bars = [
        [knock,  0,    0.20, "................", "................", "................", 12],
        [answer, 0,    0.20, "................", "..............gx", "................", 6],
        [knock,  0.17, 0.12, "X.....x.........", "............X...", "................"],
        [pickup, 0.17, 0.10, "X.....x.....x...", "....X......gX..g", "..x...x...x...o.", 6],
        [knock,  0.23, 0,    "X..x..X...x.....", "....X.......X...", "X.x.X.x.X.x.X.o."],
        [answer, 0.23, 0.07, "X.....X...x...x.", "....X....g..X...", "X.x.X.x.X.x.X.x."],
        [drag,   0.23, 0,    "X.....x.X....x..", "....X.......X...", "o...x.x.o...x.x."],
        [answer, 0.23, 0.08, "X..x..X.......x.", "....X.....gxX.xx", "X.x.X.x.X.o.....", 15],
        [knock,  0,    0.23, "X...............", "................", "................", 12],
        [pickup, 0.18, 0.15, "X.....X.....x.x.", "........X...g.gx", "........o.......", 6],
        [answer, 0.24, 0.08, "X..x..X...x...x.", "....X....g..X..g", "X.x.X.x.X.x.X.o."],
        [cutoff, 0.24, 0.10, "X.....x.X.......", "......g.X.......", "o.......x......."]
    ];

    ~contactBounce.stop;
    s.bind { ~contactBounceSpace.tryPerform(\release, 0.04) };
    riffBus = Bus.audio(s, 2);
    riffGroup = Group.head(s.defaultGroup);
    riffSpace = Synth.tail(riffGroup, \cbRiffSpace, [\in, riffBus, \tick, tick,
        \delayMix, delayMix, \reverbMix, reverbMix]);
    ~contactBounceSpace = riffSpace;
    riffSpace.onFree {
        riffBus.free;
        if(~contactBounceSpace === riffSpace) { ~contactBounceSpace = nil };
    };
    ~contactBounce = Routine({
        bars.do { |bar, barIndex|
            var riff = bar[0], strings = bar[1], contact = bar[2];
            16.do { |step|
                var note = riff.detect { |hit| hit[0] == step };
                var kick = bar[3][step], snare = bar[4][step], hat = bar[5][step];
                s.bind {
                    if(note.notNil) {
                        var hz = note[1].midicps, hold = note[2] * tick;
                        if(strings > 0) {
                            Synth.head(riffGroup, \cbStrings, [\out, riffBus, \freq, hz, \hold, hold, \amp, strings]);
                            Synth(\cbBass, [\freq, hz / 2, \hold, hold, \amp, strings * 0.85]);
                        };
                        if(contact > 0) {
                            Synth.head(riffGroup, \cbContact, [\out, riffBus, \freq, hz * 8, \amp, contact,
                                \pan, [-0.55, 0.4, -0.18].wrapAt(step + barIndex),
                                \gap, tick / [2, 3, 4].wrapAt(step + barIndex),
                                \tick, tick, \stutter, if(step == bar[6], stutterMix, 0)]);
                        };
                    };
                    if(kick != $.) { Synth(\cbKick, [\amp, if(kick == $X, 0.54, 0.38)]) };
                    if(snare != $.) {
                        var send = switch(snare, $X, 1, $x, 0.35, $g, 0);
                        Synth(\cbSnare, [\amp, switch(snare, $X, 0.37, $x, 0.24, $g, 0.12),
                            \room, roomMix * send]);
                    };
                    if(hat != $.) {
                        Synth(\cbHat, [\amp, if(hat == $x, 0.065, 0.12),
                            \tail, if(hat == $o, 0.19, 0.045)]);
                    };
                    if((barIndex == (bars.size - 1)) and: { step == riff.last[0] }) {
                        riffSpace.release;
                    };
                };
                tick.wait;
            };
        };
    }).play(SystemClock);
};
)
