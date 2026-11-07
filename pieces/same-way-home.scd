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
    var bus, group, space, play, sections, mainHarmony, lampHarmony;
    var lead, walkingLeads, response, introPhrases, introBars, lamp, drums;
    var presets = "SWH_INSTRUMENTS".getenv;
    var voices = IdentityDictionary.new, makeVoice, sendNote, alive = true;

    if(presets.isNil) { Error("Start Emacs sclang with this project's bin/sclang launcher.").throw };
    s.bootSync;

    // Plugin voices feed the shared room and a separate long string-effect chain.
    // Drive and cabinet filtering give the recorded guitar and bass some weight.
    SynthDef(\swhInstrument, { |out = 0, amp = 0, pan = 0, send = 0.3, drive = 1, cutoff = 6000, stringSend = 0,
        tremRate = 4, tremDepth = 0, tremPhase = 0|
        var raw = VSTPlugin.ar(nil, 2);
        var body = HPF.ar(LeakDC.ar(raw), 35);
        var driven = (body * drive).tanh / drive.sqrt;
        var signal = LPF.ar(driven, cutoff);
        var tremolo = SinOsc.kr(tremRate, tremPhase).range(1 - Lag.kr(tremDepth.clip(0, 1), 0.08), 1);
        signal = Balance2.ar(signal[0], signal[1], pan) * Lag.kr(amp, 0.08) * tremolo;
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
    // Notes are offsets from the chord root. -1 selects its third in the lead,
    // or its diatonic fourth in the response. Bass inversions have separate pitches.
    lead = [[0,12,1.7], [3,19,1.0], [6,14,2.4], [10,24,1.6],
        [14,-1,1.6], [17,26,1.0], [20,14,2.2], [24,19,1.8], [29,14,1.0]];
    response = [[2,26,1.5], [8,19,1.4], [12,24,1.5],
        [16,31,1.1], [22,26,1.5], [27,-1,1.5]];
    // The walking lead sits an octave above these offsets. Rows add pick velocity.
    // Held chord tones connect the rests. Six-pick flourishes settle into a held fifth.
    walkingLeads = [
        [[0,7,8.0,89], [4,14,2.8,77], [7,12,7.0,83], [11,-1,5.5,80],
            [16,19,8.0,88], [21,14,4.5,79], [27,12,7.0,84]],
        [[1,12,7.5,85], [5,7,5.0,76], [9,14,7.0,81],
            [14,19,0.8,82], [15,19,0.8,70], [16,19,0.8,78],
            [17,19,0.8,72], [18,19,0.8,80], [19,19,7.0,76],
            [21,-1,5.5,83], [24,14,5.0,78], [28,12,6.0,85]]
    ];
    // Two-bar conversations. Rows are [sixteenth, MIDI pitch, hold, velocity].
    // D natural minor throughout. The opening A-E-D figure returns over new bass notes.
    introPhrases = [
        // Dm9
        (chord: [53,57,60,64],
            lead: [[0,69,2.6,86], [3,64,1.8,73], [6,62,2.5,80], [10,65,2.5,86],
                [13,60,2,72], [16,62,2.7,84], [19,69,1.8,78], [22,67,2.7,81],
                [26,64,2.8,86], [29,62,2.6,74]],
            counter: [[2,53,2.4,73], [5,57,2.2,76], [8,60,1.6,70], [10,65,2.7,78],
                [14,57,2,71], [17,53,2.4,75], [20,58,2.2,72], [23,62,2.5,78],
                [26,64,2.7,80], [30,57,1.5,70]],
            bass: [[0,38,7,86], [10,33,4,77], [18,36,5,80], [27,38,3,82]]),
        // Dm9/C
        (chord: [53,57,62,64],
            lead: [[0,65,2.5,88], [3,60,2,75], [6,64,2.8,82], [10,69,2.5,85],
                [13,62,2.2,73], [16,65,2.6,84], [19,64,2,77], [22,62,2.6,80],
                [26,57,2.6,85], [29,60,2.3,77]],
            counter: [[1,50,2.5,76], [5,53,2.4,78], [8,57,1.7,74], [10,62,2.8,81],
                [14,55,2.4,73], [17,53,2.3,77], [20,57,2.3,75], [23,62,2.5,79],
                [26,57,2.8,82], [30,64,1.6,73]],
            bass: [[0,36,7,88], [9,33,5,79], [18,38,5,82], [28,36,2,77]]),
        // Bbmaj7(#11)
        (chord: [53,57,62,64],
            lead: [[0,69,2.6,88], [3,64,1.8,77], [5,62,2.2,80], [9,65,2.7,85],
                [12,72,2.5,79], [16,69,2.6,87], [19,64,2.4,79], [23,62,2,77],
                [26,58,3.2,85], [30,62,1.4,75]],
            counter: [[2,53,2.5,76], [6,57,2.2,78], [8,62,2.5,75], [12,64,2.8,80],
                [15,60,1.7,74], [18,62,2.6,79], [21,53,2.7,75], [25,57,2.2,79],
                [28,64,2.5,82]],
            bass: [[0,34,7,88], [10,41,4,79], [18,38,5,82], [27,36,3,80]]),
        // Gm9
        (chord: [53,58,62,69],
            lead: [[0,67,2.5,88], [3,62,2,76], [6,69,2.6,83], [10,70,2.8,86],
                [14,65,1.8,78], [16,67,2.5,85], [19,62,2.4,78], [22,58,2.5,80],
                [26,69,2.8,85], [29,67,2.4,76]],
            counter: [[2,58,2.3,76], [5,53,2.4,77], [8,57,2.1,75], [10,62,2.8,81],
                [14,60,2.4,75], [17,58,2.3,78], [20,53,2.4,75], [23,55,2.4,78],
                [26,62,2.8,82], [30,57,1.6,74]],
            bass: [[0,31,7,88], [10,38,4,79], [18,41,5,81], [27,33,3,78]]),
        // Dm(add9)/A
        (chord: [53,57,62,64],
            lead: [[0,69,5,81], [7,64,3.5,75], [12,62,4,80], [18,65,3.5,78],
                [23,64,3,76], [28,62,3.5,82]],
            counter: [[3,53,4,71], [10,57,4.5,74], [16,62,4,77], [22,57,3.5,73],
                [28,64,3.5,78]],
            bass: [[0,33,10,81], [14,38,7,74], [25,40,4,77]]),
        // Cadd9
        (chord: [52,55,60,62],
            lead: [[0,67,2.5,86], [3,72,2,78], [6,64,2.5,82], [10,62,2.8,87],
                [13,67,2,77], [16,65,2.4,85], [19,64,2,79], [22,62,2.5,82],
                [26,60,1.7,80], [28,64,1.5,84], [30,62,1.4,88]],
            counter: [[2,55,2.5,75], [5,52,2.3,77], [8,60,1.8,73], [10,62,2.8,82],
                [14,57,2,75], [17,55,2.4,78], [20,64,2.3,76], [23,60,2.1,79],
                [26,55,1.8,78], [28,52,1.5,80], [30,62,1.4,84]],
            bass: [[0,36,7,86], [10,43,4,79], [18,40,5,81], [28,36,2,84]])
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
    // Each harmony lasts two bars. Extensions sit above the independent bass.
    mainHarmony = [
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [53,57,60,64]), // Dm9
        (root: 34, bass: 22, third: 4, fourth: 6, chord: [53,57,62,64]), // Bbmaj7(#11)
        (root: 43, bass: 31, third: 3, fourth: 5, chord: [53,58,62,69]), // Gm9
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [50,57,62,64])  // Dm(add9)
    ];
    lampHarmony = [
        (root: 41, bass: 29, third: 4, fourth: 5, chord: [57,60,64,67]), // Fmaj9
        (root: 36, bass: 28, third: 4, fourth: 5, chord: [55,60,62,64]), // Cadd9/E
        (root: 34, bass: 22, third: 4, fourth: 6, chord: [53,57,62,64]), // Bbmaj7(#11)
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [53,57,60,64])  // Dm9
    ];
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
                var walking = section.style == \walk;
                ("Same Way Home — " ++ section.name ++ " (bar " ++ (barNumber + 1) ++ ")").postln;
                s.bind {
                    space.set(\wash, section.wash, \echoCutoff, if(opening, 2500, 3300));
                    voices[\guitar][\node].set(\drive, if(opening, 1.35, if(walking, 1.65, 2.6)),
                        \cutoff, if(opening, 3600, if(walking, 6200, 5000)),
                        \tremRate, bpm / 60 * 2, \tremDepth, if(walking, 0.40, 0), \tremPhase, 0);
                    voices[\counter][\node].set(\drive, if(opening, 1.25, if(walking, 1.45, 1.8)),
                        \cutoff, if(opening, 3900, if(walking, 6000, 5600)),
                        \tremRate, bpm / 60 * 2, \tremDepth, if(walking, 0.26, 0), \tremPhase, pi);
                    voices[\bass][\node].set(\cutoff, if(opening, 1800, 2200));
                };
                section.bars.do { |bar|
                    var style = section.style, isIntro = style == \intro;
                    var isArrival = style == \arrival;
                    var harmony = if(isArrival and: { bar >= 4 }, mainHarmony.last, {
                        if(sectionIndex == 2, lampHarmony, mainHarmony).wrapAt(bar.div(2))
                    });
                    var root = harmony.root, third = harmony.third;
                    var chord = harmony.chord;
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
                        voices[\guitar][\node].set(\amp, guitar * if(walking, 3.2, 2.6) * fade);
                        voices[\counter][\node].set(\amp, counterLevel * 2.5 * fade);
                        voices[\bass][\node].set(\amp, section.bass * 3.2 * fade);
                        voices[\piano][\node].set(\amp, piano * 3);
                        voices[\lamp][\node].set(\amp, section.lamp * lampLevel * 3);
                        voices[\swell][\node].set(\amp, section.bed * swellLevel * swell);
                    };
                    16.do { |step|
                        var pairStep = (bar % 2 * 16) + step;
                        var notes = if(isIntro, phrase.lead, if(walking, walkingLeads.wrapAt(bar.div(2)), lead));
                        var note = notes.detect { |hit| hit[0] == pairStep };
                        var counter = if(isIntro, phrase.counter, response).detect { |hit| hit[0] == pairStep };
                        var bassNote = phrase.bass.detect { |hit| hit[0] == pairStep };
                        var lampNote = lamp.detect { |hit| hit[0] == ((bar % lampBars * 16) + step) };
                        s.bind {
                            if(note.notNil) {
                                var pitch = if(isIntro, note[1],
                                    root + if(note[1] == -1, third + 12, note[1]) + if(walking, 12, 0));
                                if((guitar * fade) > 0) {
                                    sendNote.(\guitar, pitch, (note[2] * tick) + 0.32,
                                        if(isIntro or: { walking }, note[3], if([0,14].includes(pairStep), 99, 84)));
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
                                var counterPitch = root + if(counter[1] == -1,
                                    harmony.fourth + 24, counter[1]);
                                sendNote.(\counter, if(isIntro, counter[1], counterPitch),
                                    (counter[2] * tick) + 0.42, if(isIntro, counter[3], 78));
                            };
                            if(isIntro) {
                                if(bassNote.notNil) {
                                    sendNote.(\bass, bassNote[1], bassNote[2] * tick, bassNote[3]);
                                };
                            } {
                                if([0,6,10].includes(step) and: { fade > 0 }) {
                                    sendNote.(\bass, harmony.bass, (tick * if(step == 0, 3.0, 1.4)) + 0.12,
                                        if(step == 0, 104, 83));
                                };
                            };
                            if((step == 0) and: { bar % 2 == 0 }) {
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
