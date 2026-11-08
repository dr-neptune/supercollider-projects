// Earlier chromatic intro and harmony, retained for comparison.
// Same Way Home | Around the Usual Time, track 1 draft | 72 bars at 116 BPM
// In Emacs, use this project's bin/sclang. Evaluate the whole file to play.
// In Emacs, C-c C-s stops. Re-evaluating restarts. Use the flake's VST3-enabled interpreter.
(
~sameWayHomeLoading.stop;
~sameWayHome.stop;
s.bind { ~sameWayHomeSpace.tryPerform(\release, 0.05) };
~sameWayHomeSpace = nil;
~sameWayHomeLoading = Routine({
    var bpm = 116, tick = 60 / bpm / 4;
    var masterLevel = 0.82, lampLevel = 1.0, swellLevel = 1.0;
    var bus, group, space, play, sections, roots, thirds, chords;
    var lead, response, introPhrases, introBars, lamp, drums;
    var presets = "SWH_INSTRUMENTS".getenv;
    var voices = IdentityDictionary.new, makeVoice, sendNote, alive = true;

    if(presets.isNil) { Error("Start Emacs sclang with this project's bin/sclang launcher.").throw };
    s.bootSync;

    // Plugin voices feed the shared room and a separate long string-effect chain.
    // Drive and cabinet filtering give the recorded guitar and bass some weight.
    SynthDef(\swhInstrument, { |out = 0, amp = 0, pan = 0, send = 0.3, drive = 1, cutoff = 6000, stringSend = 0|
        var raw = VSTPlugin.ar(nil, 2);
        var body = HPF.ar(LeakDC.ar(raw), 35);
        var driven = (body * drive).tanh / drive.sqrt;
        var signal = LPF.ar(driven, cutoff);
        signal = Balance2.ar(signal[0], signal[1], pan) * Lag.kr(amp, 0.08);
        Out.ar(out, signal);
        Out.ar(out + 2, signal * send);
        Out.ar(out + 4, signal * stringSend);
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
    SynthDef(\swhSpace, { |in, out = 0, tick = 0.13, amp = 0.82, wash = 0.4, gate = 1, echoCutoff = 3300|
        var dry = In.ar(in, 2);
        var send = LPF.ar(HPF.ar(In.ar(in + 2, 2), 200), Lag.kr(echoCutoff, 0.8));
        var times = tick * [2, 3];
        var echo = CombL.ar(send.reverse, times, times, times * 5) * 0.34;
        var roomIn = DelayC.ar(send + echo, 0.03, 0.019);
        var room = FreeVerb2.ar(roomIn[0], roomIn[1], 1, 0.86, 0.57);
        var strings = LPF.ar(HPF.ar(In.ar(in + 4, 2), 220), 5200);
        var chorusTime = SinOsc.kr([0.19, 0.23], [0, pi]).range(0.014, 0.024);
        var chorus = strings + (DelayC.ar(strings.reverse, 0.05, chorusTime) * 0.65);
        var tape = LPF.ar(CombC.ar(chorus.reverse, 1, tick * [3, 5], [4.5, 5.5]), 3400) * 0.28;
        var cloud = JPverb.ar(chorus + tape, t60: 8, damp: 0.35, size: 1.8,
            earlyDiff: 0.75, modDepth: 0.25, modFreq: 0.35,
            low: 0.5, mid: 1, high: 0.55);
        var bloom = LPF.ar((cloud * 2.2).tanh / 2.2, 4800);
        var stringEffects = (chorus - strings) * 0.18 + tape + (bloom * 0.85);
        var fade = EnvGen.kr(Env.asr(0.005, 1, 8.5, -3), gate, doneAction: Done.freeGroup);
        var signal = LeakDC.ar(dry + echo + ((room + stringEffects) * Lag.kr(wash, 0.8)));
        Out.ar(out, Limiter.ar(signal * amp, 0.94, 0.01) * fade);
    }).add;
    s.sync;

    // Phrases occupy 32 sixteenths. The answer begins at step 14 (seven eighths).
    // Notes are offsets from the bass root; -1 selects the current chord's third.
    lead = [[0,12,1.7], [3,19,1.0], [6,14,2.4], [10,24,1.6],
        [14,-1,1.6], [17,26,1.0], [20,14,2.2], [24,19,1.8], [29,13,1.0]];
    response = [[2,26,1.5], [8,19,1.4], [12,24,1.5],
        [16,31,1.1], [22,26,1.5], [27,29,1.5]];
    // Two-bar conversations. Rows are [sixteenth, MIDI pitch, hold, velocity].
    // Bass roots descend D, Db, C, B, Bb, A beneath closely connected upper voices.
    // Dm9, Dbmaj7(#11), Cmaj9, Bm7b5(add11), Bbmaj7(#11), A7(b9), then D minor.
    introPhrases = [
        (chord: [53,57,60,64],
            lead: [[0,62,2.6,86], [3,57,1.8,73], [6,64,2.5,80], [10,65,2.5,86],
                [13,60,2,72], [16,62,2.7,84], [19,69,1.8,78], [22,67,2.7,81],
                [26,64,2.8,86], [29,62,2.6,74]],
            counter: [[2,53,2.4,73], [5,57,2.2,76], [8,60,1.6,70], [10,65,2.7,78],
                [14,57,2,71], [17,53,2.4,75], [20,59,2.2,72], [23,62,2.5,78],
                [26,64,2.7,80], [30,57,1.5,70]],
            bass: [[0,38,7,86], [10,33,4,77], [18,36,5,80], [27,38,3,82]]),
        (chord: [53,56,60,67],
            lead: [[0,65,2.5,88], [3,60,2,75], [6,67,2.8,82], [10,68,2.5,85],
                [13,63,2.2,73], [16,65,2.6,84], [19,60,2,77], [22,61,2.6,80],
                [26,56,2.6,85], [29,60,2.3,77]],
            counter: [[1,49,2.5,76], [5,53,2.4,78], [8,56,1.7,74], [10,60,2.8,81],
                [14,55,2.4,73], [17,53,2.3,77], [20,56,2.3,75], [23,61,2.5,79],
                [26,56,2.8,82], [30,55,1.6,73]],
            bass: [[0,37,7,88], [9,32,5,79], [18,36,5,82], [28,37,2,77]]),
        (chord: [52,55,59,62],
            lead: [[0,64,2.6,88], [3,67,1.8,77], [5,62,2.2,80], [9,71,2.7,85],
                [12,69,2.5,79], [16,67,2.6,87], [19,64,2.4,79], [23,62,2,77],
                [26,60,3.2,85], [30,64,1.4,75]],
            counter: [[2,55,2.5,76], [6,59,2.2,78], [8,64,2.5,75], [12,57,2.8,80],
                [15,59,1.7,74], [18,60,2.6,79], [21,55,2.7,75], [25,59,2.2,79],
                [28,62,2.5,82]],
            bass: [[0,36,7,88], [10,43,4,79], [18,40,5,82], [27,38,3,80]]),
        (chord: [53,57,62,64],
            lead: [[0,65,2.5,88], [3,62,2,76], [6,69,2.6,83], [10,71,2.8,86],
                [14,64,1.8,78], [16,65,2.5,85], [19,62,2.4,78], [22,57,2.5,80],
                [26,64,2.8,85], [29,62,2.4,76]],
            counter: [[2,57,2.3,76], [5,53,2.4,77], [8,59,2.1,75], [10,62,2.8,81],
                [14,64,2.4,75], [17,57,2.3,78], [20,53,2.4,75], [23,59,2.4,78],
                [26,64,2.8,82], [30,62,1.6,74]],
            bass: [[0,35,7,88], [10,41,4,79], [18,33,5,81], [27,35,3,78]]),
        (chord: [53,57,62,64],
            lead: [[0,62,5,81], [7,64,3.5,75], [12,65,4,80], [18,69,3.5,78],
                [23,72,3,76], [28,64,3.5,82]],
            counter: [[3,53,4,71], [10,57,4.5,74], [16,62,4,77], [22,60,3.5,73],
                [28,64,3.5,78]],
            bass: [[0,34,10,81], [14,41,7,74], [25,38,4,77]]),
        (chord: [49,55,58,64],
            lead: [[0,64,2.5,86], [3,69,2,78], [6,67,2.5,82], [10,62,2.8,87],
                [13,64,2,77], [16,65,2.4,85], [19,64,2,79], [22,61,2.5,82],
                [26,58,1.7,80], [28,61,1.5,84], [30,64,1.4,88]],
            counter: [[2,57,2.5,75], [5,55,2.3,77], [8,52,1.8,73], [10,62,2.8,82],
                [14,58,2,75], [17,55,2.4,78], [20,61,2.3,76], [23,57,2.1,79],
                [26,55,1.8,78], [28,52,1.5,80], [30,61,1.4,84]],
            bass: [[0,33,7,86], [10,40,4,79], [18,31,5,81], [28,37,2,84]])
    ];
    // Guitar, piano, kick grid, snare grid, hat grid.
    introBars = [
        [0.125,0,"................","................","................"],
        [0.135,0,"................","................","................"],
        [0.140,0,"x...............","................","................"],
        [0.145,0,"................","........g.......","............x..."],
        [0.150,0,"x...............","........g.......","..x.........x..."],
        [0.150,0,"..............x.","........x.......","......x........."],
        [0.160,0,"x...............","........x.......","....x.......x..."],
        [0.145,0,"x.........x.....","........x.......","..x.........x..."],
        [0.100,0,"x...............","................","................"],
        [0.120,0,"................","........g.......","............x..."],
        [0.150,0,"x.........x.....","........x.......","....x.......x..."],
        [0.165,0,"x...........x...","....x.......x...","....x.....x....."]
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
        (name: "Leaving", bars: 12, style: \intro, guitar: 0, counter: 0, bass: 0.11, piano: 0, bed: 0.045, lamp: 0, wash: 0.48),
        (name: "The familiar route", bars: 16, style: \walk, guitar: 0.15, counter: 0.065, bass: 0.16, piano: 0.025, bed: 0.035, lamp: 0, wash: 0.40),
        (name: "The lamp comes on", bars: 8, style: \notice, guitar: 0.10, counter: 0.035, bass: 0.13, piano: 0, bed: 0.085, lamp: 0.13, wash: 0.52),
        (name: "Continuing home", bars: 16, style: \walk, guitar: 0.15, counter: 0.080, bass: 0.16, piano: 0.03, bed: 0.12, lamp: 0.10, wash: 0.57),
        (name: "The light upstairs", bars: 12, style: \bloom, guitar: 0.14, counter: 0.060, bass: 0.17, piano: 0, bed: 0.65, lamp: 0.12, wash: 0.72),
        (name: "At the door", bars: 8, style: \arrival, guitar: 0.08, counter: 0, bass: 0.11, piano: 0, bed: 0.075, lamp: 0.12, wash: 0.60)
    ];

    bus = Bus.audio(s, 6);
    group = Group.head(s.defaultGroup);
    space = Synth.tail(group, \swhSpace, [\in, bus, \tick, tick, \amp, masterLevel]);
    ~sameWayHomeSpace = space;
    space.onFree {
        alive = false;
        bus.free;
        if(~sameWayHomeSpace === space) {
            ~sameWayHomeLoading.stop;
            ~sameWayHome.stop;
            ~sameWayHomeSpace = nil;
        };
    };
    play = { |instrument, args| Synth.head(group, instrument, [\out, bus] ++ args) };
    makeVoice = { |name, engine, preset, pan, drive, cutoff, send, stringSend = 0|
        var ready = Condition.new(false), loaded = false;
        var node = Synth.head(group, \swhInstrument,
            [\out, bus, \pan, pan, \drive, drive, \cutoff, cutoff, \send, send, \stringSend, stringSend]);
        var plugin = VSTPluginController(node);
        plugin.open(engine, editor: false, action: { |controller, success|
            loaded = success;
            ready.test = true;
            ready.signal;
        });
        ready.wait;
        if(loaded.not) { Error("Could not load " ++ engine).throw };
        ready.test = false;
        plugin.readProgram(presets +/+ (preset ++ ".vstpreset"), action: { |controller, success|
            loaded = success;
            ready.test = true;
            ready.signal;
        });
        ready.wait;
        if(loaded.not) { Error("Could not load instrument preset " ++ preset).throw };
        voices[name] = (node: node, plugin: plugin, notes: Array.fill(128, 0));
    };
    sendNote = { |name, pitch, hold, velocity = 80|
        var voice = voices[name];
        var serial = voice[\notes][pitch] + 1;
        voice[\notes][pitch] = serial;
        voice[\plugin].midi.noteOff(0, pitch, 0);
        voice[\plugin].midi.noteOn(0, pitch, velocity);
        SystemClock.sched(hold, {
            if(alive and: { (~sameWayHomeSpace === space) and: { voice[\notes][pitch] == serial } }) {
                s.bind { voice[\plugin].midi.noteOff(0, pitch, 0) };
            };
            nil;
        });
    };
    try {
        VSTPlugin.search(s, ["SWH_SURGE_VST".getenv, "SWH_SFIZZ_VST".getenv],
            options: (save: false), verbose: false);
        [
            [\guitar, "sfizz.vst3", "guitar", -0.32, 2.6, 5000, 0.32, 0.75],
            [\counter, "sfizz.vst3", "guitar", 0.48, 1.8, 5600, 0.42, 0.90],
            [\bass, "sfizz.vst3", "bass", 0, 1.5, 2200, 0.05],
            [\piano, "sfizz.vst3", "piano", 0.25, 1, 5200, 0.5],
            [\lamp, "sfizz.vst3", "piano", 0.12, 1, 3400, 0.8],
            [\swell, "Surge XT.vst3", "swell", 0, 1, 4200, 0.65, 0.80]
        ].do { |spec| makeVoice.valueArray(spec) };
        // Allow the synth's queued patch change to reach its audio thread.
        0.2.wait;
        ~sameWayHome = Routine({
            var barNumber = 0;
            sections.do { |section, sectionIndex|
                var opening = section.style == \intro;
                ("Same Way Home — " ++ section.name ++ " (bar " ++ (barNumber + 1) ++ ")").postln;
                s.bind {
                    space.set(\wash, section.wash, \echoCutoff, if(opening, 2500, 3300));
                    voices[\guitar][\node].set(\drive, if(opening, 1.35, 2.6),
                        \cutoff, if(opening, 3600, 5000));
                    voices[\counter][\node].set(\drive, if(opening, 1.25, 1.8),
                        \cutoff, if(opening, 3900, 5600));
                    voices[\bass][\node].set(\cutoff, if(opening, 1800, 2200));
                };
                section.bars.do { |bar|
                    var style = section.style, isIntro = style == \intro;
                    var isArrival = style == \arrival;
                    var root = roots.wrapAt(bar), third = thirds.wrapAt(bar);
                    var chord = chords.wrapAt(bar.div(2));
                    var part = drums[if(style == \arrival, \notice, style)];
                    var intro = introBars.wrapAt(bar);
                    var phrase = introPhrases.wrapAt(bar.div(2));
                    var guitar = if(isIntro, intro[0], section.guitar);
                    var counterLevel = if(isIntro, guitar * 0.65, section.counter);
                    var piano = if(isIntro, intro[1], section.piano);
                    var fade = if(isArrival, (1 - (bar / 5)).max(0), 1);
                    var drumLevel = fade * if(isIntro, 0.65, 1);
                    var swell = if(style == \bloom, bar.linlin(0, 7, 0.65, 1), 1);
                    var lampBars = if(sectionIndex == 3, 8, 4);
                    var grid = if(isIntro, intro.copyRange(2,4), part.collect { |p| p.wrapAt(bar) });
                    s.bind {
                        voices[\guitar][\node].set(\amp, guitar * 2.6 * fade);
                        voices[\counter][\node].set(\amp, counterLevel * 2.5 * fade);
                        voices[\bass][\node].set(\amp, section.bass * 3.2 * fade);
                        voices[\piano][\node].set(\amp, piano * 3);
                        voices[\lamp][\node].set(\amp, section.lamp * lampLevel * 3);
                        voices[\swell][\node].set(\amp, section.bed * swellLevel * swell);
                    };
                    16.do { |step|
                        var pairStep = (bar % 2 * 16) + step;
                        var note = if(isIntro, phrase.lead, lead).detect { |hit| hit[0] == pairStep };
                        var counter = if(isIntro, phrase.counter, response).detect { |hit| hit[0] == pairStep };
                        var bassNote = phrase.bass.detect { |hit| hit[0] == pairStep };
                        var lampNote = lamp.detect { |hit| hit[0] == ((bar % lampBars * 16) + step) };
                        s.bind {
                            if(note.notNil) {
                                var pitch = if(isIntro, note[1], root + if(note[1] == -1, third + 12, note[1]));
                                if((sectionIndex >= 2) and: { pairStep == 29 }) { pitch = root + 14 };
                                if((guitar * fade) > 0) {
                                    sendNote.(\guitar, pitch, (note[2] * tick) + 0.32,
                                        if(isIntro, note[3], if([0,14].includes(pairStep), 99, 84)));
                                };
                                if(piano > 0) {
                                    var key = pitch + if(isIntro, 12, 0);
                                    sendNote.(\piano, key, 0.30, 74);
                                    if(step == 6) {
                                        SystemClock.sched(tick * 1.75, {
                                            if(alive and: { ~sameWayHomeSpace === space }) {
                                                s.bind { sendNote.(\piano, key, 0.16, 48) };
                                            };
                                            nil;
                                        });
                                    };
                                };
                            };
                            if(counter.notNil and: { (counterLevel * fade) > 0 }) {
                                sendNote.(\counter, if(isIntro, counter[1], root + counter[1]),
                                    (counter[2] * tick) + 0.42, if(isIntro, counter[3], 78));
                            };
                            if(isIntro) {
                                if(bassNote.notNil) {
                                    sendNote.(\bass, bassNote[1], bassNote[2] * tick, bassNote[3]);
                                };
                            } {
                                if([0,6,10].includes(step) and: { fade > 0 }) {
                                    sendNote.(\bass, root - 12, (tick * if(step == 0, 3.0, 1.4)) + 0.12,
                                        if(step == 0, 104, 83));
                                };
                            };
                            if((step == 0) and: { (bar % 2 == 0) and: { (isArrival.not) or: { bar < 4 } } }) {
                                var voicing = if(isIntro, phrase.chord, chord);
                                voicing.do { |pitch|
                                    sendNote.(\swell, pitch, tick * 30, 78);
                                };
                            };
                            if(lampNote.notNil and: { section.lamp > 0 }) {
                                sendNote.(\lamp, lampNote[1], 1.1, 72);
                            };
                            if(isArrival and: { (bar == 7) and: { step == 2 } }) {
                                sendNote.(\lamp, 76, 1.4, 56);
                            };
                            if(fade > 0) {
                                var kick = grid[0][step], snare = grid[1][step], hat = grid[2][step];
                                if(kick != $.) { play.(\swhKick, [\amp, if(kick == $X, 0.50, 0.32) * drumLevel]) };
                                if(snare != $.) {
                                    play.(\swhSnare, [\amp, switch(snare, $X, 0.34, $x, 0.22, $g, 0.10) * drumLevel,
                                        \room, if(snare == $X, 0.65, 0.18)]);
                                };
                                if(hat != $.) {
                                    play.(\swhHat, [\amp, if(hat == $x, 0.065, 0.13) * drumLevel,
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
    } { |error|
        error.reportError;
        group.free;
    };
}).play(AppClock);
)
