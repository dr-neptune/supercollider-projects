// Eight bars, 116 BPM. Play this file in Emacs with C-c r.
// EQUATION_KIT_OSC exports the same performance for the offline server.
(
var gap = 0.085, hardness = 2.4, plateCoupling = 32;
var previous = 0.0, current = 1.0; // Hénon starting point; one step per actual hat stroke.
var path = thisProcess.nowExecutingPath.dirname +/+ "../../instruments/bessel-drum-kit.scd";
var kit = thisProcess.interpreter.executeFile(path, true);
var voices = kit[\defs].reject { |d| [\bkTom, \bkRide].includes(d.name) };
var hits = kit[\events].asArray.sortBy(0), endTime = kit[\endTime] + kit[\lead];
var osc = "EQUATION_KIT_OSC".getenv, pattern, score, defaults = IdentityDictionary.new;

voices = voices ++ [
    SynthDef(\eqTom, { |out = 0, wireBus = 0, amp = 0.55, freq = 136, decay = 0.42,
        hard = 2.4, pan = 0, wireSend = 0|
        var strength = (amp * 1.68).clip(0, 1.2);
        var head = KitDuffing.ar(freq, strength, decay, hard);
        var shell = Mix(SinOsc.ar(freq * [1.4303, 1.8346, 2.2243], 0, [0.24, 0.13, 0.07]))
            * EnvGen.ar(Env.perc(0.001, 0.12)) * strength;
        var fade = EnvGen.ar(Env.linen(0.001, decay, 0.028), doneAction: 2);
        var transmission = (118 / freq).pow(4).clip(0.06, 2);
        var sympathetic = BPF.ar(head, 104, 0.26) * transmission;
        OffsetOut.ar(out, Pan2.ar((head + shell) * fade * 0.69, pan));
        OffsetOut.ar(wireBus, sympathetic * wireSend * fade);
    }),
    SynthDef(\eqWires, { |in = 16, out = 0, gap = 0.085, pan = -0.44, gate = 1|
        var drive = In.ar(in, 1);
        var contact = Mix(KitWireContact.ar(drive, gap * [0.87, 1.0, 1.16], [727, 1123, 1697])) / 3;
        // The positive contact force excites the wire rattle and the short,
        // bright individual clicks. On the last tom the drive comes from the far side.
        var shake = Decay.ar(contact, 0.022) * (1 - exp(-6.908 / (0.022 * SampleRate.ir)));
        var noise = WhiteNoise.ar;
        var rattle = (BPF.ar(noise, 2780, 0.9) + BPF.ar(noise, 5240, 0.78)) * shake.sqrt;
        var clicks = HPF.ar(contact, 1280);
        var env = EnvGen.ar(Env.asr(0.001, 1, 0.012), gate, doneAction: 2);
        Out.ar(out, Pan2.ar(((rattle * 1.1) + (clicks * 0.9)).softclip * env * 0.92, pan));
    }),
    SynthDef(\eqRide, { |out = 0, amp = 0.25, bell = 0.4, coupling = 32, pan = -0.29|
        var strength = (amp / 0.27).clip(0.05, 1.18);
        var plate = KitKarmanPlate.ar(468, strength, coupling);
        var tap = SinOsc.ar(2311) * EnvGen.ar(Env.perc(0.0005, 0.082)) * bell * strength;
        // Bring the upper-mode pickup forward over the first 32 ms so the
        // stick and the plate's energy transfer are individually audible.
        var pickup = EnvGen.ar(Env([0.18, 1, 0.8], [0.032, 0.24], [-1, -2]));
        var sound = (HPF.ar(plate, 1550) * 1.25 * pickup) + (plate * 0.17) + (tap * 0.26);
        var env = EnvGen.ar(Env.linen(0.0007, 0.81, 0.09), doneAction: 2);
        OffsetOut.ar(out, Pan2.ar(sound * env * 0.44, pan));
    })
];

// Patterns supply their own pitch and pan defaults. Preserve the instrument's
// tuning and stereo placement for each control the groove leaves unspecified.
voices.do { |def|
    var params = ();
    def.allControlNames.do { |control| params[control.name] = control.defaultValue };
    defaults[def.name] = params;
};
hits = hits.collect { |hit|
    var event = (instrument: hit[1], type: \on);
    hit[2].pairsDo { |key, value| event[key] = value };
    switch(hit[1],
        \bkHat, {
            var next = 1 - (1.4 * current.squared) + (0.3 * previous);
            var opening = next.linlin(-1.3, 1.3, 0, 1);
            previous = current; current = next;
            event[\open] = (event[\open] * 0.56) + (opening.squared * 0.43);
            event[\amp] = event[\amp] * (0.77 + (0.40 * opening));
        },
        \bkSnare, { event.putAll((wireSend: 0.95, wireNoise: 0.50)) },
        \bkTom, { event.putAll((instrument: \eqTom, hard: hardness, wireSend: 0.65)) },
        \bkRide, { event.putAll((instrument: \eqRide, coupling: plateCoupling)) }
    );
    [kit[\lead] + hit[0], event]
};

// Each performance owns its wire bus and group. Sources go to the head,
// and a single contact solver at the tail hears the sum of snare and toms.
pattern = Pproto({
    ~kitGroup = (type: \group).yield;
    ~wireBus = (type: \audioBus, channels: 1).yield;
}, Prout { |proto|
    // The group owns this one persistent node, including its cleanup.
    proto = proto.copy.putAll((type: \on, instrument: \eqWires, group: proto[\kitGroup],
        in: proto[\wireBus], gap: gap, pan: -0.44, addAction: 1, dur: 0)).yield;
    proto = Event.silent(hits.first[0], proto).yield;
    hits.do { |hit, index|
        var next = if(index + 1 < hits.size, { hits[index + 1][0] }, { endTime });
        var ev = proto.copy.putAll(defaults[hit[1][\instrument]]).putAll(hit[1]);
        ev[\wireBus] = proto[\wireBus];
        ev[\group] = proto[\kitGroup];
        ev[\dur] = next - hit[0];
        proto = ev.yield;
    };
});

if(osc.notNil) {
    voices.do(_.add);
    score = pattern.asScore(endTime + 0.1, timeOffset: 0.03);
    voices.do { |def| score.add([0, [\d_recv, def.asBytes]]) };
    score.sort.write(osc);
    0.exit;
} {
    ~equationKitBoot.stop;
    ~equationKitPlay.stop;
    ~equationKitBoot = Routine {
        s.bootSync;
        voices.do(_.add);
        s.sync;
        ~equationKitPlay = pattern.play(SystemClock);
    }.play(AppClock);
};
)
