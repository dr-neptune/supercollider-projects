// Same Way Home | Around the Usual Time | AM lead, round synth bass | 72 bars at 116 BPM
// SWH_LEAD_VOICE=guitar restores the preceding guitar version for comparison.
// SWH_AM_LEVEL adjusts only the AM channels (default 1.6972, as in the approved audition).
// In Emacs, use this project's bin/sclang. Evaluate the whole file to play.
// In Emacs, C-c C-s stops. Re-evaluating restarts. Use the flake's VST3-enabled interpreter.
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var vocalFile = if(file.isNil) { "pieces/same-way-home-diffsinger-vocal.scd".absolutePath } {
    file.absolutePath.dirname +/+ "same-way-home-diffsinger-vocal.scd"
};
var returnsFile = if(file.isNil) { "pieces/same-way-home-singer-returns.scd".absolutePath } {
    file.absolutePath.dirname +/+ "same-way-home-singer-returns.scd"
};
var useAM = ("SWH_LEAD_VOICE".getenv ? "am") != "guitar";
var amLevel = ("SWH_AM_LEVEL".getenv ? "1.6972").asFloat.clip(0, 4);
var previousSpace = ~sameWayHomeSpace;
~sameWayHomeLoading.stop;
~sameWayHome.stop;
~swhVocalLoading.stop;
~swhVocalDemo.stop;
s.bind { previousSpace.tryPerform(\release, 0.05) };
~sameWayHomeSpace = nil;
~sameWayHomeLoading = Routine({
    var bpm = 116, tick = 60 / bpm / 4;
    var masterLevel = 0.82, lampLevel = 1.0, swellLevel = 1.0;
    var bus, group, space, play, sections, mainHarmony, lampHarmony, vocalIntroHarmony, vocalIntroLamp;
    var lead, walkingLeads, response, walkingResponse, linkedBass, introPhrases, introBars, lamp, drums;
    var vocalPlayer, vocalReturns = List.new, singerCues = [], previousSetupOnly = ~swhVocalSetupOnly;
    var breakCounts = IdentityDictionary.new, breakRoom, bassSynth;
    var presets = "SWH_INSTRUMENTS".getenv;
    var phaserPath = "SWH_CHOWPHASER_VST".getenv;
    var voices = IdentityDictionary.new, makeVoice, sendNote, alive = true;
    var electronicBuses = List.new, introBuffer;

    if(presets.isNil) { Error("Start Emacs sclang with this project's bin/sclang launcher.").throw };
    if(phaserPath.isNil) { Error("Reload this project's bin/sclang launcher for CHOWPhaser.").throw };
    s.bootSync;
    // Finish the old reverb and its vocal cleanup before allocating another pair.
    while { previousSpace.notNil and: { previousSpace.isPlaying } } { 0.02.wait };
    ~swhVocalSetupOnly = true;
    { vocalFile.load }.protect { ~swhVocalSetupOnly = previousSetupOnly };
    returnsFile.load;
    (vocalFile.dirname +/+ "same-way-home-synthetic-rushes.scd").load;
    (vocalFile.dirname +/+ "same-way-home-round-bass.scd").load;
    (vocalFile.dirname +/+ "same-way-home-electronic-voice-am.scd").load;

    // Plugin voices feed the shared room and a separate long string-effect chain.
    // Drive and cabinet filtering give the recorded guitar and bass some weight.
    SynthDef(\swhInstrument, { |out = 0, amp = 0, pan = 0, send = 0.3, drive = 1, cutoff = 6000, stringSend = 0,
        tremRate = 4, tremDepth = 0, tremPhase = 0, lowBoost = 0, midBoost = 0, midFreq = 700,
        phaserMix = 0, reverseSend = 0, shaped = 0, t_note = 0|
        var raw = VSTPlugin.ar(nil, 2, id: \instrument);
        var body = HPF.ar(LeakDC.ar(raw), 35);
        var lows = BLowShelf.ar(body, 130, 0.7, lowBoost);
        var voiced = BPeakEQ.ar(lows, midFreq, 0.9, midBoost);
        var driven = (voiced * drive).tanh / drive.sqrt;
        var signal = LPF.ar(driven, cutoff);
        var phased = VSTPlugin.ar(signal, 2, id: \phaser);
        var tremolo = SinOsc.kr(tremRate, tremPhase).range(1 - Lag.kr(tremDepth.clip(0, 1), 0.08), 1);
        var noteEnvelope = EnvGen.kr(Env.perc(0.06, 0.72, 1, -3), t_note);
        signal = signal.blend(phased, Lag.kr(phaserMix, 0.1));
        signal = signal * Select.kr(shaped, [1, noteEnvelope]);
        signal = Balance2.ar(signal[0], signal[1], pan) * Lag.kr(amp, 0.08) * tremolo;
        Out.ar(out, signal);
        Out.ar(out + 2, signal * send);
        Out.ar(out + 4, signal * stringSend);
        Out.ar(out + 6, signal * reverseSend);
    }).add;

    SynthDef(\swhSpace, { |in, out = 0, tick = 0.13, amp = 0.82, wash = 0.4, gate = 1, echoCutoff = 3300,
        t_reverse = 0, reverseLevel = 0.18|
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
        // A rolling stereo buffer supplies short backwards answers to the lead.
        var reverseBuffer = LocalBuf(SampleRate.ir * 2, 2).clear;
        var reverseHead = Phasor.ar(0, 1, 0, BufFrames.ir(reverseBuffer));
        var reverseStart = (reverseHead - (BlockSize.ir * 2)).wrap(0, BufFrames.ir(reverseBuffer));
        var reverse = PlayBuf.ar(2, reverseBuffer, -1, t_reverse, reverseStart, loop: 1);
        var reverseEnv = EnvGen.kr(Env.linen(0.025, (tick * 6) - 0.105, 0.08), t_reverse);
        var reverseAnswer = LPF.ar(HPF.ar(reverse, 220), 2500) * reverseEnv * reverseLevel;
        var fade = EnvGen.kr(Env.asr(0.005, 1, 8.5, -3), gate, doneAction: Done.freeGroup);
        var signal = LeakDC.ar(dry + echo + reverseAnswer + ((room + stringEffects) * Lag.kr(wash, 0.8)));
        RecordBuf.ar(In.ar(in + 6, 2), reverseBuffer, loop: 1);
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
    // Walking rows are [sixteenth, chord offset, hold, velocity, register shift].
    // Four two-bar shapes develop the intro's A-E-D motif across the main harmony.
    // The octave figures rise to F4 over Bb, then D5 over Gm before the D-minor return.
    walkingLeads = [
        // Dm9: a low A-E-D question, answered one register higher on A.
        [[0,7,8.0,91,0], [5,14,3.5,78,0], [8,12,7.0,85,0], [15,15,2.0,75,0],
            [18,19,5.5,85,0], [23,14,3.0,79,0], [27,12,6.5,87,0]],
        // Bbmaj7(#11): A-E-D becomes major seventh, sharp eleven, and third.
        [[0,7,7.5,88,0], [6,23,5.5,82,0], [11,18,4.5,80,0], [16,16,8.0,89,0],
            [24,7,0.8,76,0], [25,7,0.8,82,12], [26,7,0.8,86,24],
            [27,7,0.8,78,0], [28,7,0.8,83,12], [29,7,4.5,87,24]],
        // Gm9: ninth and third lead into the high D, shared with the next chord.
        [[0,0,7.5,90,0], [6,7,5.5,81,0], [11,14,6.0,83,0], [16,15,5.0,87,0],
            [22,7,0.8,78,0], [23,7,0.8,83,12], [24,7,0.8,88,24],
            [25,7,0.8,79,0], [26,7,0.8,85,12], [27,7,6.0,90,24]],
        // Dm(add9): descend through C-A-E-D and leave the cadence ringing.
        [[0,19,7.0,85,0], [7,22,4.0,80,0], [12,19,6.0,84,0],
            [19,14,6.0,78,0], [26,12,7.5,91,0]]
    ];
    // Five-sixteenth entries cross the bar lines, resolving at the eight-bar cadence.
    // Rows are [sixteenth in the eight-bar cycle, chord-root offset, hold, velocity].
    walkingResponse = [
        [1,31,5.5,77], [6,26,2.5,70], [11,24,5.5,76], [16,19,4.0,72],
        [21,-1,3.0,75], [26,26,3.5,71], [31,24,5.5,77], [36,31,4.0,75],
        [41,26,2.5,70], [46,24,5.5,77], [51,19,4.0,72], [56,-1,3.0,75],
        [61,26,3.5,71], [66,31,5.5,78], [71,26,2.5,71], [76,24,5.5,76],
        [81,19,4.0,72], [86,-1,3.0,75], [91,26,3.5,71], [96,24,6.0,79],
        [101,19,4.0,72], [106,26,2.5,71], [111,27,4.0,76], [116,31,4.0,78],
        [121,26,3.5,72], [126,24,6.0,79]
    ];
    // Accepted two-bar kick/bass hook: step, interval, reference hold, velocity.
    // The synth's own slow decay continues between these monophonic attacks.
    linkedBass = [
        [0,0,2.5,107], [5.5,0,1.0,85], [10,7,2.25,96],
        [16,0,2.5,107], [22,12,1.5,88], [25.5,7,1.0,94], [30,0,1.0,82]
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
    // Preserve the accepted lamp-backed vocal opening before the latest guitar arrangement.
    vocalIntroHarmony = [
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [50,57,60,64]),
        (root: 34, bass: 22, third: 4, fourth: 6, chord: [46,53,57,60]),
        (root: 43, bass: 31, third: 3, fourth: 5, chord: [43,50,53,57]),
        (root: 38, bass: 26, third: 3, fourth: 5, chord: [50,57,62,64])
    ];
    vocalIntroLamp = [[0,69,74], [12,76,77], [24,74,74]];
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
        (name: "Leaving", bars: 12, style: \vocalIntro, guitar: 0.10, counter: 0.035, bass: 0.13, piano: 0, bed: 0.085, lamp: 0.13, wash: 0.52),
        (name: "The familiar route", bars: 16, style: \walk, guitar: 0.15, counter: 0.065, bass: 0.16, piano: 0.025, bed: 0.035, lamp: 0, wash: 0.40),
        (name: "The lamp comes on", bars: 8, style: \notice, guitar: 0.10, counter: 0.035, bass: 0.13, piano: 0, bed: 0.085, lamp: 0.13, wash: 0.52),
        (name: "Continuing home", bars: 16, style: \walk, guitar: 0.15, counter: 0.080, bass: 0.16, piano: 0.03, bed: 0.12, lamp: 0.10, wash: 0.57),
        (name: "The light upstairs", bars: 12, style: \bloom, guitar: 0.14, counter: 0.060, bass: 0.17, piano: 0, bed: 0.65, lamp: 0.12, wash: 0.72),
        (name: "At the door", bars: 8, style: \arrival, guitar: 0.08, counter: 0, bass: 0.11, piano: 0, bed: 0.075, lamp: 0.12, wash: 0.60)
    ];

    bus = Bus.audio(s, 12);
    group = Group.head(s.defaultGroup);
    space = Synth.tail(group, \swhSpace, [\in, bus, \tick, tick, \amp, masterLevel]);
    bassSynth = Synth.head(group, \swhRoundBass,
        [\out, bus, \amp, 0.28, \level, sections.first.bass / 0.16]);
    breakRoom = Synth.before(space, \swhCircuitSpace, [\in, bus.index + 8, \sendIn, bus.index + 10, \out, bus]);
    ~sameWayHomeSpace = space;
    space.onFree {
        alive = false;
        vocalPlayer.tryPerform(\stop);
        vocalReturns.do { |player| player.stop };
        // Pattern cleanup sends its node frees with server latency. Keep the
        // buffers reserved until those voices have actually stopped reading.
        SystemClock.sched(s.latency + 0.1, {
            singerCues.do { |cue| cue.buffer.free };
            introBuffer.tryPerform(\free);
            nil;
        });
        bus.free;
        electronicBuses.do(_.free);
        if(~sameWayHomeSpace === space) {
            ~sameWayHomeLoading.stop;
            ~sameWayHome.stop;
            ~sameWayHomeSpace = nil;
        };
    };
    play = { |instrument, args|
        Synth.head(group, instrument, [\out, bus.index + 8, \roomBus, bus.index + 10] ++ args)
    };
    makeVoice = { |name, engine, preset, pan, drive, cutoff, send, stringSend = 0|
        if(useAM and: { [\guitar, \counter].includes(name) }) {
            var sourceBus = Bus.audio(s, 2);
            var node = Synth.head(group, \swhElectronicChannel,
                [\in, sourceBus, \out, bus, \pan, pan, \gain, amLevel]);
            electronicBuses.add(sourceBus);
            voices[name] = (node: node, electronic: true, sourceBus: sourceBus,
                color: if(name == \counter, 1, 0));
        } {
            var ready = Condition.new(false), loaded = false, phaser;
            var node = Synth.head(group, \swhInstrument,
                [\out, bus, \pan, pan, \drive, drive, \cutoff, cutoff, \send, send, \stringSend, stringSend]);
            var plugin = VSTPluginController(node, \instrument);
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
            if([\guitar, \counter].includes(name)) {
                phaser = VSTPluginController(node, \phaser);
                ready.test = false;
                phaser.open("ChowPhaserStereo.vst3", editor: false, action: { |controller, success|
                    loaded = success;
                    ready.test = true;
                    ready.signal;
                });
                ready.wait;
                if(loaded.not) { Error("Could not load CHOWPhaser Stereo").throw };
                // Feedback, modulation, LFO Hz, depth, multiplier, skew, stages.
                // CHOWPhaser exposes the right channel as the second group of ten parameters.
                phaser.setn(0, [0.16, 0.6, "0.12", 0.45, 0, 0.5, "4"]);
                phaser.setn(10, [0.16, 0.6, "0.13", 0.45, 0, 0.5, "4"]);
            };
            voices[name] = (node: node, plugin: plugin, notes: Array.fill(128, 0));
        };
    };
    sendNote = { |name, pitch, hold, velocity = 80|
        var voice = voices[name];
        if(voice.electronic == true) {
            Synth.before(voice.node, \swhElectronicNote,
                [\out, voice.sourceBus, \freq, pitch.midicps, \hold, hold,
                \velocity, velocity / 127, \color, voice.color]);
        } {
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
    };
    try {
        introBuffer = Buffer.read(s, vocalFile.dirname.dirname +/+ "samples/same-way-home-diffsinger.wav");
        singerCues = ~swhSingerReturnCues.collect { |cue|
            cue.copy.put(\buffer, Buffer.read(s, cue.sample))
        };
        s.sync;
        VSTPlugin.search(s, ["SWH_SURGE_VST".getenv, "SWH_SFIZZ_VST".getenv, phaserPath],
            options: (save: false), verbose: false);
        [
            [\guitar, "sfizz.vst3", "guitar", -0.32, 2.6, 5000, 0.32, 0.75],
            [\counter, "sfizz.vst3", "guitar", 0.48, 1.8, 5600, 0.42, 0.90],
            [\piano, "sfizz.vst3", "piano", 0.25, 1, 5200, 0.5],
            [\lamp, "sfizz.vst3", "piano", 0.12, 1, 3400, 0.8],
            [\swell, "Surge XT.vst3", "swell", 0, 1, 4200, 0.65, 0.80]
        ].do { |spec| makeVoice.valueArray(spec) };
        // Allow the synth's queued patch change to reach its audio thread.
        0.2.wait;
        ~sameWayHome = Routine({
            var barNumber = 0;
            // Preload and own the intro sample until all of its voices stop on interruption.
            vocalPlayer = Pproto({
                ~voiceGroup = (type: \group).yield;
                ~words = introBuffer.bufnum;
                ~voiceBus = (type: \audioBus, channels: 2).yield;
                ~voiceEffect = (type: \on, instrument: \swhDiffSingerSpace,
                    in: ~voiceBus, amp: 1, addAction: 1).yield;
            }, Pseq([
                (type: \rest, dur: 12 * 60 / bpm),
                Pbind(\instrument, \swhDiffSingerSung, \group, Pkey(\voiceGroup),
                    \out, Pkey(\voiceBus), \bufnum, Pkey(\words),
                    \amp, 0.58, \dur, Pseq([36]) * (60 / bpm)),
                (type: \rest, dur: 12)
            ])).play(SystemClock);
            sections.do { |section, sectionIndex|
                var opening = section.style == \intro;
                var walking = section.style == \walk;
                ("Same Way Home — " ++ section.name ++ " (bar " ++ (barNumber + 1) ++ ")").postln;
                s.bind {
                    space.set(\wash, section.wash, \echoCutoff, if(opening, 2500, 3300));
                    if(useAM) {
                        // The accepted AM voice and sends, carried through every section.
                        voices[\guitar][\node].set(\drive, 1.8, \cutoff, 7000,
                            \send, 0.28, \stringSend, 0.40, \reverseSend, 0.22,
                            \tremRate, bpm / 60 * 2, \tremDepth, 0.08, \tremPhase, 0);
                        voices[\counter][\node].set(\drive, 1.4, \cutoff, 5500,
                            \send, 0.30, \stringSend, 0.40, \reverseSend, 0,
                            \tremRate, bpm / 60 * 2, \tremDepth, 0.05, \tremPhase, pi);
                    } {
                        // Thick, saturated guitar mids and a rounded cabinet top for the main riff.
                        voices[\guitar][\node].set(\drive, if(opening, 1.35, if(walking, 9, 2.6)),
                            \lowBoost, if(walking, 3.5, 0), \midBoost, if(walking, 6.5, 0),
                            \midFreq, if(walking, 420, 700),
                            \cutoff, if(opening, 3600, if(walking, 2600, 5000)),
                            \phaserMix, if(walking, 0.4, 0), \reverseSend, if(walking, 1, 0),
                            \tremRate, bpm / 60 * 2, \tremDepth, if(walking, 0.40, 0), \tremPhase, 0);
                        voices[\counter][\node].set(\drive, if(opening, 1.25, if(walking, 5.5, 1.8)),
                            \lowBoost, if(walking, 2, 0), \midBoost, if(walking, 4, 0),
                            \cutoff, if(opening, 3900, if(walking, 3000, 5600)),
                            \phaserMix, if(walking, 0.25, 0),
                            \tremRate, bpm / 60 * 2, \tremDepth, if(walking, 0.26, 0), \tremPhase, pi);
                    };
                    voices[\lamp][\node].set(\shaped, 0, \cutoff, 3400, \send, 0.8, \pan, 0.12);
                };
                section.bars.do { |bar|
                    var style = section.style, isIntro = style == \intro;
                    var isVocalIntro = style == \vocalIntro;
                    var isArrival = style == \arrival;
                    var harmony = if(isVocalIntro, {
                        vocalIntroHarmony.wrapAt(bar.div(2))
                    }, {
                        if(isArrival and: { bar >= 4 }, mainHarmony.last, {
                            if(sectionIndex == 2, lampHarmony, mainHarmony).wrapAt(bar.div(2))
                        })
                    });
                    var root = harmony.root, third = harmony.third;
                    var chord = harmony.chord;
                    var part = drums[if(isArrival or: { isVocalIntro }, \notice, style)];
                    var intro = introBars.wrapAt(bar);
                    var phrase = introPhrases.wrapAt(bar.div(2));
                    var guitar = if(isIntro, intro[0], section.guitar);
                    var counterLevel = if(isIntro, guitar * 0.65, section.counter);
                    var piano = if(isIntro, intro[1], section.piano);
                    var fade = if(isArrival, (1 - (bar / 5)).max(0), 1);
                    var drumLevel = fade * if(isIntro, 0.65, 1);
                    var swell = if(style == \bloom, bar.linlin(0, 7, 0.65, 1), 1);
                    var singerSpace = if((barNumber >= 56) and: { barNumber < 60 }, -1.5.dbamp, 1);
                    var leadVocalSpace = if(useAM, {
                        if(isVocalIntro or: { (sectionIndex == 2) or: { isArrival } }, -3.dbamp, singerSpace)
                    }, 1);
                    var lampBars = if(sectionIndex == 3, 8, 4);
                    var grid = if(isIntro, intro.copyRange(2,4), part.collect { |p| p.wrapAt(bar) });
                    var breakHits = if(isVocalIntro or: { isIntro }, [], { ~swhBreakEvents.(style, bar) });
                    var bassHits;
                    if(walking) {
                        bassHits = linkedBass.select { |hit| hit[0].div(16) == (bar % 2) }.collect { |hit|
                            [hit[0] % 16, harmony.bass + hit[1], hit[3]]
                        };
                        breakHits = breakHits.reject { |hit| hit[1] == \kick };
                        bassHits.do { |hit|
                            breakHits = breakHits.add([hit[0], \kick,
                                if(hit[0] == 0, 0.55, 0.43), 0.33, 1, 0, 0, 0.1]);
                        };
                        breakHits = breakHits.sort { |a, b| a[0] < b[0] };
                    } {
                        // The sparse passages keep their drum rhythms; bass follows each kick.
                        bassHits = if(isVocalIntro or: { isIntro }, {
                            (0..15).select { |step| grid[0][step] != $. }.collect { |step|
                                [step, harmony.bass, if(grid[0][step] == $X, 104, 83)]
                            }
                        }, {
                            breakHits.select { |hit| hit[1] == \kick }.collect { |hit|
                                [hit[0], harmony.bass, if(hit[2] >= 0.5, 104, 83)]
                            }
                        });
                    };
                    s.bind {
                        voices[\guitar][\node].set(\amp, guitar * if(walking, 2.0, 2.6) * fade * leadVocalSpace);
                        voices[\counter][\node].set(\amp, counterLevel * if(walking, 1.7, 2.5) * fade * leadVocalSpace);
                        bassSynth.set(\level, section.bass / 0.16 * fade);
                        voices[\piano][\node].set(\amp, piano * 3);
                        voices[\lamp][\node].set(\amp, if(isVocalIntro and: { bar >= 4 }, 0.30,
                            section.lamp * lampLevel * 3));
                        if(isVocalIntro and: { bar == 4 }) {
                            voices[\lamp][\node].set(\shaped, 1, \cutoff, 6200, \send, 0.12, \pan, 0.02);
                        };
                        voices[\swell][\node].set(\amp, section.bed * swellLevel * swell * singerSpace);
                    };
                    16.do { |step|
                        var pairStep = (bar % 2 * 16) + step;
                        var notes = if(isIntro, phrase.lead, if(walking, walkingLeads.wrapAt(bar.div(2)), lead));
                        var note = notes.detect { |hit| hit[0] == pairStep };
                        var counter = if(walking, walkingResponse, if(isIntro, phrase.counter, response)).detect { |hit|
                            hit[0] == if(walking, (bar % 8 * 16) + step, pairStep)
                        };
                        var lampNote = if(isVocalIntro, vocalIntroLamp, lamp).detect { |hit|
                            hit[0] == ((bar % lampBars * 16) + step)
                        };
                        singerCues.do { |cue|
                            if((cue.startBeat * 4) == ((barNumber * 16) + step)) {
                                vocalReturns.add(~swhSingerReturn.(cue).play(SystemClock));
                            };
                        };
                        s.bind {
                            if(walking and: { (bar % 4 == 3) and: { step == 12 } }) {
                                space.set(\t_reverse, 1);
                            };
                            if(note.notNil) {
                                var pitch = if(isIntro, note[1],
                                    root + if(note[1] == -1, third + 12, note[1]) + if(walking, 12, 0));
                                var guitarPitch = pitch + if(walking, { note[4] - 12 }, 0);
                                if((guitar * fade) > 0) {
                                    sendNote.(\guitar, guitarPitch, (note[2] * tick) + 0.32,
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
                                    (counter[2] * tick) + 0.42, if(isIntro or: { walking }, counter[3], 78));
                            };
                            if((step == 0) and: { bar % 2 == 0 }) {
                                var voicing = if(isIntro, phrase.chord, chord);
                                voicing.do { |pitch|
                                    sendNote.(\swell, pitch, tick * 30, 78);
                                };
                            };
                            if(lampNote.notNil and: { section.lamp > 0 }) {
                                var pitch = if(isVocalIntro and: { root == 43 }, lampNote[2], lampNote[1]);
                                if(isVocalIntro) { voices[\lamp][\node].set(\t_note, 1) };
                                sendNote.(\lamp, pitch, 1.1, 72);
                            };
                            if(isArrival and: { (bar == 7) and: { step == 2 } }) {
                                sendNote.(\lamp, 76, 1.4, 56);
                            };
                            if((fade > 0) and: { isVocalIntro or: { isIntro } }) {
                                var kick = grid[0][step], snare = grid[1][step], hat = grid[2][step];
                                // Keep the approved intro rhythm with the same synthetic kit as the rest of the song.
                                if(kick != $.) {
                                    play.(\swhCircuitKick, [\amp, if(kick == $X, 0.50, 0.32) * drumLevel,
                                        \hold, 0.30, \send, 0.10]);
                                };
                                if(snare != $.) {
                                    play.(if(snare == $g, \swhCircuitGhost, \swhCircuitSnare),
                                        [\amp, switch(snare, $X, 0.34, $x, 0.22, $g, 0.03) * drumLevel,
                                        \hold, 0.30, \pan, -0.08, \send, if(snare == $g, 0.06, 0.25)]);
                                };
                                if(hat != $.) {
                                    play.(\swhCircuitHat, [\amp, if(hat == $x, 0.065, 0.13) * drumLevel,
                                        \hold, if(hat == $o, 0.22, 0.045), \pan, 0.28, \send, 0.15]);
                                };
                            };
                        };
                        bassHits.select { |hit| hit[0].floor == step }.do { |hit|
                            SystemClock.sched((hit[0] - step) * tick, {
                                if(alive and: { (~sameWayHomeSpace === space) and: { fade > 0 } }) {
                                    s.bind {
                                        bassSynth.set(\freq, hit[1].midicps,
                                            \velocity, hit[2] / 107, \t_hit, 1);
                                    };
                                };
                                nil;
                            });
                        };
                        breakHits.select { |hit| hit[0].floor == step }.do { |hit|
                            SystemClock.sched((hit[0] - step) * tick, {
                                if(alive and: { (~sameWayHomeSpace === space) and: { fade > 0 } }) {
                                    var count = breakCounts[hit[1]] ? 0;
                                    var shade = [1, 0.985, 1.025, 0.995].wrapAt(count) * (hit[8] ? 1);
                                    breakCounts[hit[1]] = count + 1;
                                    s.bind {
                                        Synth.head(group, ~swhCircuitInstruments[hit[1]],
                                            [\out, bus.index + 8, \roomBus, bus.index + 10,
                                            \amp, hit[2] * drumLevel, \hold, hit[3],
                                            \rate, hit[4].abs * if(hit[1] == \tomhi, 1.5, 1),
                                            \shade, shade, \pan, hit[5], \send, hit[7],
                                            \soft, if(hit[1] == \rush, 0, {
                                                if(hit[1] == \ghost or: { hit[2] < 0.15 }, 1, 0)
                                            })]);
                                    };
                                };
                                nil;
                            });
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
