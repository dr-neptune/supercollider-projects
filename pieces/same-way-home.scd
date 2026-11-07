// Same Way Home | Around the Usual Time, track 1 draft | 72 bars at 116 BPM
// In Emacs, use this project's bin/sclang. Evaluate the whole file to play.
// In Emacs, C-c C-s stops. Re-evaluating restarts. Requires the flake's SC3 plugins.
(
s.waitForBoot {
    var bpm = 116, tick = 60 / bpm / 4;
    var masterLevel = 0.82, lampLevel = 1.0, swellLevel = 1.0;
    var bus, group, space, play, sections, roots, thirds, chords;
    var lead, response, introA, introB, introBars, lamp, drums;

    // Double-tracked baritone strings. Each side has its own pick and tuning.
    SynthDef(\swhStrings, { |out = 0, freq = 73.4, hold = 0.12, amp = 0.21, pan = 0, send = 0.24|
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
        var signal = Balance2.ar(strings[0], strings[1], pan) * mute * amp;
        signal = LeakDC.ar(signal);
        Out.ar(out, signal);
        Out.ar(out + 2, signal * send);
    }).add;

    // A damped bass string, with a brief scrape where the finger meets the fret.
    SynthDef(\swhBass, { |out = 0, freq = 37, hold = 0.12, amp = 0.18|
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
    SynthDef(\swhContact, { |out = 0, freq = 580, amp = 0.16, pan = 0, gap = 0.046, tick = 0.13, stutter = 0|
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
        var signal = (dry + (flicker * stutter)) * amp;
        Line.kr(0, 1, shape.duration + (tick * 2.25).max(gap) + 0.01, doneAction: 2);
        Out.ar(out, signal);
        Out.ar(out + 2, signal * 0.42);
    }).add;

    SynthDef(\swhKick, { |out = 0, amp = 0.52|
        var pitch = 49 + EnvGen.ar(Env([116, 23, 0], [0.012, 0.085], -5));
        var beater = BPF.ar(WhiteNoise.ar, 2800, 0.7) * EnvGen.ar(Env.perc(0.001, 0.018));
        var env = EnvGen.ar(Env.perc(0.001, 0.23), doneAction: 2);
        Out.ar(out, Pan2.ar(((SinOsc.ar(pitch) + (beater * 0.48)) * 1.6).tanh * env * amp));
    }).add;

    SynthDef(\swhSnare, { |out = 0, amp = 0.36, room = 0|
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

    SynthDef(\swhHat, { |out = 0, amp = 0.12, tail = 0.048|
        var strike = WhiteNoise.ar;
        var metal = Mix(BPF.ar(strike, [4310, 5870, 7310, 9460], 0.16));
        var edge = HPF.ar(strike * 0.55, 6800) + (metal * 0.45);
        var env = EnvGen.ar(Env.perc(0.001, tail), doneAction: 2);
        Out.ar(out, Pan2.ar(edge * env * amp, 0.35));
    }).add;
    // The recurring lamp figure has a felt strike and a long, warm resonance.
    SynthDef(\swhLamp, { |out = 0, freq = 440, amp = 0.10, pan = 0.12|
        var key = Trig1.kr(1, 0.85);
        var piano = Mix(MdaPiano.ar(freq, key, vel: 72, decay: 0.88, release: 0.85,
            hard: 0.32, muffle: 0.58, stereo: 0.2, random: 0.05)) * 0.5;
        var ring = SinOsc.ar(freq * [1, 2.003], 0, [0.10, 0.025]).sum
            * EnvGen.ar(Env.perc(0.002, 2.5));
        var env = EnvGen.ar(Env.linen(0.001, 0.9, 2.3, 1, -4), doneAction: 2);
        var signal = Pan2.ar(LPF.ar(piano + ring, 3200) * env * amp, pan);
        Out.ar(out, signal);
        Out.ar(out + 2, signal * 0.8);
    }).add;

    // Long string resonances swell into each other across chord changes.
    SynthDef(\swhSwell, { |out = 0, freq = 220, amp = 0.08, hold = 4.5, attack = 1.0, pan = 0|
        var pick = PinkNoise.ar * EnvGen.ar(Env.perc(0.002, 0.038));
        var string = DWGPluckedStiff.ar(freq, 0.65, 1, 0.23,
            c1: 0.12, c3: 9, inp: pick * 0.8, fB: 4);
        var drift = SinOsc.ar(freq * (1 + LFNoise2.kr(0.4, 0.0012))) * 0.08;
        var body = LPF.ar(((string * 2.6) + drift).tanh, 2200);
        var chorus = DelayC.ar(body, 0.035,
            SinOsc.kr([0.17, 0.13], [0, 2], 0.002, [0.011, 0.017]));
        var cloud = body + (chorus * 0.65)
            + (CombC.ar(body, 0.12, [0.071, 0.089], 1.7) * 0.24);
        var env = EnvGen.ar(Env.linen(attack, hold, 2.8, 1, [2, 0, -3]), doneAction: 2);
        var signal = Balance2.ar(cloud[0], cloud[1], pan) * env * amp;
        Out.ar(out, signal);
        Out.ar(out + 2, signal * 0.85);
    }).add;

    SynthDef(\swhSpace, { |in, out = 0, tick = 0.13, amp = 0.82, wash = 0.4, gate = 1|
        var dry = In.ar(in, 2);
        var send = LPF.ar(HPF.ar(In.ar(in + 2, 2), 200), 3300);
        var times = tick * [2, 3];
        var echo = CombL.ar(send.reverse, times, times, times * 5) * 0.34;
        var roomIn = DelayC.ar(send + echo, 0.03, 0.019);
        var room = FreeVerb2.ar(roomIn[0], roomIn[1], 1, 0.86, 0.57);
        var fade = EnvGen.kr(Env.asr(0.005, 1, 3.2, -3), gate, doneAction: Done.freeGroup);
        var signal = LeakDC.ar(dry + echo + (room * Lag.kr(wash, 0.8)));
        Out.ar(out, Limiter.ar(signal * amp, 0.94, 0.01) * fade);
    }).add;
    s.sync;

    // Phrases occupy 32 sixteenths. The answer begins at step 14 (seven eighths).
    // Notes are offsets from the bass root; -1 selects the current chord's third.
    lead = [[0,12,1.7], [3,19,1.0], [6,14,2.4], [10,24,1.6],
        [14,-1,1.6], [17,26,1.0], [20,14,2.2], [24,19,1.8], [29,13,1.0]];
    response = [[2,26,1.5], [8,19,1.4], [12,24,1.5],
        [16,31,1.1], [22,26,1.5], [27,29,1.5]];
    introA = [[0,38,1.7], [3,38,0.6], [6,39,1.6], [10,38,0.7], [12,44,2.5]];
    introB = [[0,38,1.7], [3,38,0.6], [6,39,1.6], [10,43,1.8], [14,41,0.7], [15,39,0.6]];
    // Guitar, piano, kick grid, snare grid, hat grid.
    introBars = [
        [0,0.15,"................","................","................"],
        [0,0.15,"................","..............gx","................"],
        [0.12,0.09,"X.....x.........","............X...","................"],
        [0.12,0.08,"X.....x.....x...","....X......gX..g","..x...x...x...o."],
        [0.16,0,"X..x..X...x.....","....X.......X...","X.x.X.x.X.x.X.o."],
        [0.16,0.05,"X.....X...x...x.","....X....g..X...","X.x.X.x.X.x.X.x."],
        [0.16,0,"X.....x.X....x..","....X.......X...","o...x.x.o...x.x."],
        [0.16,0.05,"X..x..X.......x.","....X.....gxX.xx","X.x.X.x.X.o....."],
        [0,0.15,"X...............","................","................"],
        [0.13,0.10,"X.....X.....x.x.","........X...g.gx","........o......."],
        [0.17,0.04,"X..x..X...x...x.","....X....g..X..g","X.x.X.x.X.x.X.o."],
        [0.14,0.06,"X.....x.X.....x.","....X.......X..g","X.x.x.x.X.x.x.o."]
    ];
    roots = [38,38,34,34,43,43,38,38];
    thirds = [3,3,4,4,3,3,3,3];
    chords = [[50,57,60,64], [46,53,57,60], [43,50,53,57], [50,57,62,64]];
    lamp = [[0,69], [12,76], [24,74]];
    drums = (
        walk: [["X..x..X...x.....","X.....x.X.....x."],
            ["....X.......X...","....X....g..X..."], ["X.x.x.x.X.x.x.o.","x.x.X.x.x.x.X.x."]],
        notice: [["X.......x.......","X..............."],
            ["........X.......","........X......."], ["..x...x...x...x.","..x...x...x...x."]],
        bloom: [["X.....x.X.......","X.......X...x..."],
            ["........X.......","........X.....g."], ["o.......x.......","o.......x...x..."]]
    );
    sections = [
        (name: "Leaving", bars: 12, style: \intro, guitar: 0, counter: 0, bass: 0.13, piano: 0, bed: 0.010, lamp: 0, wash: 0.35),
        (name: "The familiar route", bars: 16, style: \walk, guitar: 0.15, counter: 0.065, bass: 0.16, piano: 0.025, bed: 0.035, lamp: 0, wash: 0.40),
        (name: "The lamp comes on", bars: 8, style: \notice, guitar: 0.10, counter: 0.035, bass: 0.13, piano: 0, bed: 0.085, lamp: 0.13, wash: 0.52),
        (name: "Continuing home", bars: 16, style: \walk, guitar: 0.15, counter: 0.080, bass: 0.16, piano: 0.03, bed: 0.09, lamp: 0.10, wash: 0.57),
        (name: "The light upstairs", bars: 12, style: \bloom, guitar: 0.14, counter: 0.060, bass: 0.17, piano: 0, bed: 0.35, lamp: 0.12, wash: 0.72),
        (name: "At the door", bars: 8, style: \arrival, guitar: 0.08, counter: 0, bass: 0.11, piano: 0, bed: 0.05, lamp: 0.12, wash: 0.60)
    ];

    ~sameWayHome.stop;
    s.bind { ~sameWayHomeSpace.tryPerform(\release, 0.05) };
    bus = Bus.audio(s, 4);
    group = Group.head(s.defaultGroup);
    space = Synth.tail(group, \swhSpace, [\in, bus, \tick, tick, \amp, masterLevel]);
    ~sameWayHomeSpace = space;
    space.onFree {
        bus.free;
        if(~sameWayHomeSpace === space) {
            ~sameWayHome.stop;
            ~sameWayHomeSpace = nil;
        };
    };
    play = { |instrument, args| Synth.head(group, instrument, [\out, bus] ++ args) };
    ~sameWayHome = Routine({
        var barNumber = 0;
        sections.do { |section, sectionIndex|
            ("Same Way Home — " ++ section.name ++ " (bar " ++ (barNumber + 1) ++ ")").postln;
            s.bind { space.set(\wash, section.wash) };
            section.bars.do { |bar|
                var style = section.style, isIntro = style == \intro;
                var isArrival = style == \arrival;
                var root = roots.wrapAt(bar), third = thirds.wrapAt(bar);
                var chord = chords.wrapAt(bar.div(2));
                var part = drums[if(style == \arrival, \notice, style)];
                var intro = introBars.wrapAt(bar);
                var guitar = if(isIntro, intro[0], section.guitar);
                var piano = if(isIntro, intro[1], section.piano);
                var fade = if(isArrival, (1 - (bar / 5)).max(0), 1);
                var swell = if(style == \bloom, bar.linlin(0, 7, 0.65, 1), 1);
                var lampBars = if(sectionIndex == 3, 8, 4);
                var grid = if(isIntro, intro.copyRange(2,4), part.collect { |p| p.wrapAt(bar) });
                16.do { |step|
                    var pairStep = (bar % 2 * 16) + step;
                    var note = if(isIntro, [introA,introB].wrapAt(bar), lead).detect { |hit|
                        hit[0] == if(isIntro, step, pairStep)
                    };
                    var counter = response.detect { |hit| hit[0] == pairStep };
                    var lampNote = lamp.detect { |hit| hit[0] == ((bar % lampBars * 16) + step) };
                    s.bind {
                        if(note.notNil) {
                            var pitch = if(isIntro, note[1], root + if(note[1] == -1, third + 12, note[1]));
                            if((sectionIndex >= 2) and: { pairStep == 29 }) { pitch = root + 14 };
                            if((guitar * fade) > 0) {
                                play.(\swhStrings, [\freq, pitch.midicps, \hold, note[2] * tick,
                                    \amp, guitar * fade, \pan, -0.32, \send, 0.24]);
                            };
                            if(piano > 0) {
                                play.(\swhContact, [\freq, (pitch + if(isIntro, 36, 12)).midicps,
                                    \amp, piano, \pan, 0.35, \tick, tick,
                                    \gap, tick / 3, \stutter, if(step == 6, 0.65, 0)]);
                            };
                        };
                        if(counter.notNil and: { (section.counter * fade) > 0 }) {
                            play.(\swhStrings, [\freq, (root + counter[1]).midicps,
                                \hold, counter[2] * tick, \amp, section.counter * fade,
                                \pan, 0.52, \send, 0.38]);
                        };
                        if(([0,6,10].includes(step)) and: { (fade > 0) and: { (isIntro.not) or: { guitar > 0 } } }) {
                            play.(\swhBass, [\freq, (if(isIntro, 38, root) - 12).midicps,
                                \hold, tick * if(step == 0, 3.0, 1.4), \amp, section.bass * fade]);
                        };
                        if((step == 0) and: { (bar % 2 == 0) and: { (isArrival.not) or: { bar < 4 } } }) {
                            var voicing = if(isIntro, [50,57], chord);
                            voicing.do { |pitch, i|
                                play.(\swhSwell, [\freq, pitch.midicps, \amp, section.bed * swellLevel * swell / voicing.size.sqrt,
                                    \attack, if(style == \bloom, 0.75, 1.4), \hold, tick * 16,
                                    \pan, i.linlin(0, voicing.size - 1, -0.7, 0.7)]);
                            };
                        };
                        if(lampNote.notNil and: { section.lamp > 0 }) {
                            play.(\swhLamp, [\freq, lampNote[1].midicps, \amp, section.lamp * lampLevel]);
                        };
                        if(isArrival and: { (bar == 7) and: { step == 2 } }) {
                            play.(\swhLamp, [\freq, 76.midicps, \amp, 0.07 * lampLevel]);
                        };
                        if(fade > 0) {
                            var kick = grid[0][step], snare = grid[1][step], hat = grid[2][step];
                            if(kick != $.) { play.(\swhKick, [\amp, if(kick == $X, 0.50, 0.32) * fade]) };
                            if(snare != $.) {
                                play.(\swhSnare, [\amp, switch(snare, $X, 0.34, $x, 0.22, $g, 0.10) * fade,
                                    \room, if(snare == $X, 0.65, 0.18)]);
                            };
                            if(hat != $.) {
                                play.(\swhHat, [\amp, if(hat == $x, 0.065, 0.13) * fade,
                                    \tail, if(hat == $o, 0.22, 0.045)]);
                            };
                        };
                    };
                    tick.wait;
                };
                barNumber = barNumber + 1;
            };
        };
        s.bind { space.release };
        "Same Way Home — final resonance".postln;
    }).play(SystemClock);
};
)
