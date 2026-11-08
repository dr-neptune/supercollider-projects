// Same Way Home | Around the Usual Time | AM lead, round synth bass | 120 bars at 116 BPM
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
var formFile = vocalFile.dirname +/+ "same-way-home-form.scd";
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
    var bus, group, space, play, sections, introBars;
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
    formFile.load;
    sections = ~swhFormSections;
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
            cue.copy.put(\startBeat, ~swhFormCueStarts[cue.name]).put(\buffer, Buffer.read(s, cue.sample))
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
            sections.do { |section|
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
                    var config = ~swhFormBar.(barNumber + 1);
                    var events = ~swhFormEvents.(barNumber + 1);
                    var isVocalIntro = config.role == \leaving;
                    var guitar = config.leadGain, counterLevel = config.counterGain;
                    var piano = config.pianoGain, fade = 1, drumLevel = config.drumGain;
                    var leadVocalSpace = if(useAM, config.leadSpace, 1);
                    var intro = introBars.wrapAt(bar);
                    var grid = intro.copyRange(2,4);
                    var sourceDrums = if(isVocalIntro, {
                        (0..15).select { |step| grid[0][step] != $. }.collect { |step|
                            [step, \kick, if(grid[0][step] == $X, 0.50, 0.32), 0.30, 1, 0, 0, 0.1]
                        }
                    }, { ~swhBreakEvents.(config.style, bar) });
                    var rhythm = ~swhFormRhythm.(barNumber + 1, sourceDrums);
                    var bassHits = rhythm.bass, breakHits = if(isVocalIntro, [], rhythm.drums);
                    s.bind {
                        voices[\guitar][\node].set(\amp, guitar * if(walking, 2.0, 2.6) * fade * leadVocalSpace);
                        voices[\counter][\node].set(\amp, counterLevel * if(walking, 1.7, 2.5) * fade * leadVocalSpace);
                        bassSynth.set(\level, config.bassGain / 0.16);
                        voices[\piano][\node].set(\amp, piano * 3);
                        voices[\lamp][\node].set(\amp, if(isVocalIntro and: { bar >= 4 }, 0.30,
                            config.lampGain * lampLevel * 3));
                        if(isVocalIntro and: { bar == 4 }) {
                            voices[\lamp][\node].set(\shaped, 1, \cutoff, 6200, \send, 0.12, \pan, 0.02);
                        };
                        voices[\swell][\node].set(\amp, config.padGain * swellLevel * config.singerSpace);
                    };
                    16.do { |step|
                        var note = events.lead.detect { |hit| hit[0] == step };
                        var counter = events.counter.detect { |hit| hit[0] == step };
                        var lampNote = events.lamp.detect { |hit| hit[0] == step };
                        var pianoNote = events.piano.detect { |hit| hit[0] == step };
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
                                if(guitar > 0) { sendNote.(\guitar, note[1], (note[2] * tick) + 0.32, note[3]) };
                            };
                            if(pianoNote.notNil) {
                                var key = pianoNote[1];
                                sendNote.(\piano, key, pianoNote[2] * tick, pianoNote[3]);
                                if(step == 6) {
                                    SystemClock.sched(tick * 1.75, {
                                        if(alive and: { ~sameWayHomeSpace === space }) {
                                            s.bind { sendNote.(\piano, key, 0.16, 48) };
                                        };
                                        nil;
                                    });
                                };
                            };
                            if(counter.notNil and: { counterLevel > 0 }) {
                                sendNote.(\counter, counter[1], (counter[2] * tick) + 0.42, counter[3]);
                            };
                            events.pad.select { |hit| hit[0] == step }.do { |hit|
                                sendNote.(\swell, hit[1], tick * hit[2], hit[3]);
                            };
                            if(lampNote.notNil) {
                                if(isVocalIntro) { voices[\lamp][\node].set(\t_note, 1) };
                                sendNote.(\lamp, lampNote[1], lampNote[2] * tick, lampNote[3]);
                            };
                            if(isVocalIntro) {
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
