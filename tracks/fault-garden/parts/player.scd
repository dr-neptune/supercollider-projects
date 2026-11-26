// Play or export a Fault Garden arrangement using the shared sample and voice.
(
{ |root, arrangement|
    var voice = (root.dirname.dirname +/+ "instruments/fault-garden-voice.scd").load;
    var breaks = (root +/+ arrangement[\breaks]).load;
    var gestures = (root +/+ arrangement[\gestures]).load;
    var sources = [breaks[\load].(root)[1]];
    var roomPrint = arrangement[\roomPrint];
    var oscPath = "FG_SCORE_OSC".getenv;
    var breakBars = arrangement[\breakBars] ? (0..7);
    var beatSeconds = 60 / 170, beatsPerBar = arrangement[\beatsPerBar], bars = breakBars.size;
    var leadIn = 0.25, tail = 4.5;
    var end = leadIn + (bars * beatsPerBar * beatSeconds);
    var duration = end + tail;
    var mix, definitions, timeline;
    var seeds = Array.newClear(gestures.size);
    var freeAt = Array.fill(63, -1), offsets = (0..62);
    var noteOrder = gestures.collect { |note, index| [note, index] }.sort { |a, b| a[0][0] < b[0][0] };

    roomPrint !? { sources = sources.add(root +/+ roomPrint[\source]) };
    sources.do { |source|
        if(File.exists(source).not) { Error("Missing Fault Garden sample: " ++ source).throw };
    };

    // The voice uses seed modulo 63. Keep the same seed when its slot is free
    // and reserve the slot through release, including the next control block.
    noteOrder.do { |entry|
        var note = entry[0], index = entry[1], seed = 3201 + index;
        var advance = offsets.detect { |offset| freeAt[(seed + offset) % 63] <= note[0] };
        if(advance.isNil) { Error("Fault Garden ran out of independent voice seeds").throw };
        seed = seed + advance;
        freeAt[seed % 63] = note[0] + note[1] + (((note.at(8) ? 0.83) + 0.005) / beatSeconds);
        seeds[index] = seed;
    };

    mix = SynthDef(\faultGardenMix, { |voiceBus, breakBus, gate = 1|
        var body = HPF.ar(In.ar(voiceBus, 2), 30);
        var drums = HPF.ar(In.ar(breakBus, 2), 32);
        var echo = CombC.ar(LPF.ar(body.reverse, 4600), 0.7, [0.265, 0.529], 1.32);
        var roomInput = body + (echo * 0.28);
        var room = FreeVerb2.ar(roomInput[0], roomInput[1], 1, 0.77, 0.65);
        var signal = (body * 0.88) + (echo * 0.14) + (room * 0.23) + (drums * 0.82);
        var fade = EnvGen.kr(Env.asr(0.01, 1, 1.25), gate);
        arrangement[\drumReturn] !? { |effect| signal = signal + effect.value(drums) };
        arrangement[\voiceReturn] !? { |effect| signal = signal + effect.value(body) };
        Out.ar(0, Limiter.ar(LeakDC.ar(signal) * fade, 0.89, 0.003));
    });
    definitions = [voice, mix] ++ breaks[\defs];

    // Build the same timed messages for desktop playback and offline rendering.
    timeline = { |group, mixer, voiceBus, breakBus, buffers, nextId|
        var events = List.new;
        var add = { |beat, message| events.add([leadIn + (beat * beatSeconds), message]) };
        var slice = { |beat, hit, buffer|
            add.(beat, [\s_new, \faultGardenSlice, nextId.value, 0, group,
                \out, breakBus, \buf, buffer, \startFrame, hit[1], \dur, hit[2],
                \rate, hit[3], \amp, hit[4], \pan, hit[5]]);
        };
        gestures.do { |note, index|
            var onset = note[0], hold = note[1], midi = note[2], cents = note[3];
            var pan = note[4], amp = note[5], attack = note[6], positions = note[7];
            var release = note.at(8) ? 0.83, glide = note.at(9) ? 0.16;
            var first = positions[0], id = nextId.value;
            var hz = { |offset| (midi + ((cents + offset) / 100)).midicps };
            add.(onset, [\s_new, \faultGardenVoice, id, 0, group, \out, voiceBus,
                \freq, hz.(first[1]), \pressure, first[2], \morph, first[3], \motion, first[4],
                \pan, pan, \amp, amp, \attack, attack, \release, release, \glide, glide, \seed, seeds[index]]);
            positions.drop(1).do { |position|
                add.(onset + position[0], [\n_set, id, \freq, hz.(position[1]),
                    \pressure, position[2], \morph, position[3], \motion, position[4]]);
            };
            add.(onset + hold, [\n_set, id, \gate, 0]);
        };
        breakBars.do { |variant, bar|
            breaks[\hits].(variant).do { |hit|
                slice.((bar * beatsPerBar) + hit[0], hit, buffers[0]);
            };
        };
        roomPrint !? { roomPrint[\hits].do { |hit| slice.(hit[0], hit, buffers[1]) } };
        arrangement[\mixCues].do { |cue| add.(cue.first, [\n_set, mixer] ++ cue.drop(1)) };
        events.add([end + 2.55, [\n_set, mixer, \gate, 0]]);
        events.asArray.sort { |a, b| a[0] < b[0] };
    };

    if(oscPath.notNil) {
        var group = 1000, mixer = 1001, id = 1001, voiceBus = 16, breakBus = 18;
        var buffers = Array.series(sources.size);
        var startBar = ("FG_START_BAR".getenv ? "1").asInteger;
        var barCount = ("FG_BAR_COUNT".getenv ? bars.asString).asInteger;
        var setup, events, clock;
        if((startBar != 1) or: { barCount != bars }) {
            Error("Fault Garden exports the complete % bar sketch".format(bars)).throw;
        };
        setup = [[0] ++ definitions.collect { |def| [\d_recv, def.asBytes] }
            ++ sources.collect { |source, i| [\b_allocRead, buffers[i], source] },
            [0.15, [\g_new, group, 0, 1],
                [\s_new, \faultGardenMix, mixer, 1, group, \voiceBus, voiceBus, \breakBus, breakBus]]];
        events = timeline.(group, mixer, voiceBus, breakBus, buffers, { id = id + 1 });
        clock = TempoClock.new(1);
        Score(setup ++ events ++ [[duration - 0.05, [\n_free, group]] ++ buffers.collect { |id| [\b_free, id] },
            [duration, [0]]]).write(oscPath, clock);
        clock.stop;
        ("FAULT_GARDEN_SCORE_READY duration=" ++ duration ++ " events=" ++ events.size).postln;
        0.exit;
    } {
        var server = Server.default;
        var player, group, voiceBus, breakBus, buffers = List.new, stop, emergency, bootOwner;
        var active = true;

        bootOwner = ~faultGardenStop.value;
        stop = {
            if(active) {
                active = false;
                CmdPeriod.remove(emergency);
                if(player !== thisThread) { player.tryPerform(\stop) };
                group.tryPerform(\free);
                buffers.do { |buffer| buffer.free };
                voiceBus.tryPerform(\free);
                breakBus.tryPerform(\free);
                if(~faultGardenStop === stop) {
                    ~faultGardenStop = nil;
                    ~faultGardenGroup = nil;
                };
                if((bootOwner === server) and: { server.serverBooting }) { server };
            };
        };
        emergency = {
            var interruptedBoot = stop.value;
            // CmdPeriod clears SC's pending boot callbacks before running this hook.
            // Clear the abandoned boot state only for a local startup we requested.
            if(interruptedBoot.notNil and: { server.isLocal }) {
                if(server.applicationRunning) {
                    server.quit(watchShutDown: false);
                } {
                    server.statusWatcher.quit(watchShutDown: false);
                };
            };
        };
        ~faultGardenStop = stop;
        CmdPeriod.add(emergency);
        player = Routine({
            var mixer, events, elapsed = 0;
            try {
                if(server.serverRunning.not) {
                    if(server.serverBooting.not) { bootOwner = server };
                    server.bootSync;
                };
                definitions.do { |def| def.send(server) };
                sources.do { |source| buffers.add(Buffer.read(server, source)) };
                server.sync;

                voiceBus = Bus.audio(server, 2);
                breakBus = Bus.audio(server, 2);
                group = Group.head(server.defaultGroup);
                ~faultGardenGroup = group;
                mixer = Synth.tail(group, \faultGardenMix, [\voiceBus, voiceBus, \breakBus, breakBus]);
                events = timeline.(group.nodeID, mixer.nodeID, voiceBus.index, breakBus.index,
                    buffers.collect(_.bufnum), { server.nextNodeID });

                "FAULT_GARDEN_PLAYING — % bars in %/4".format(bars, beatsPerBar).postln;
                events.do { |event|
                    (event[0] - elapsed).max(0).wait;
                    server.sendBundle(nil, event[1]);
                    elapsed = event[0];
                };
                (duration - elapsed).wait;
                stop.value;
            } { |error|
                stop.value;
                error.throw;
            };
        }).play(SystemClock);
    };
}
)
