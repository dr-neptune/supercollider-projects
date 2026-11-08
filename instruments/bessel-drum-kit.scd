// Bessel drum kit. Evaluate to play eight bars and the closing downbeat.
// Each SynthDef is also playable on its own, e.g. Synth(\bkTom, [\freq, 123]).
// BESSEL_KIT_OSC exports the same sequence for offline rendering.
(
arg materialOnly = false;
var beat = 60 / 116, lead = 0.04, endTime = (32 * beat) + 2.40;
var oscPath = "BESSEL_KIT_OSC".getenv;
var angles = Array.fill(64, { |i| 2pi * i / 64 });
var cylJ = { |order, x| angles.sum { |t| cos((order * t) - (x * sin(t))) } / angles.size };
var modI = { |order, x| angles.sum { |t| exp(x * cos(t)) * cos(order * t) } / angles.size };
var kNodes = Array.fill(96, { |i| cosh((i + 0.5) * 0.085) });
var modK0 = { |x| kNodes.sum { |v| exp(x.neg * v) } * 0.085 };
var kickTable = Signal.fill(513, { |i| cylJ.(1, i.linlin(0, 512, -10, 10)) }).asWavetableNoWrap.asArray;
var kScale = modK0.(0.19);
var crashDecay = Array.fill(257, { |i| modK0.(0.19 + (4.5 * i / 256)) / kScale });
var output = { |out, sig, pan, amp| OffsetOut.ar(out, Pan2.ar(LeakDC.ar(sig), pan, amp)) };
var defs, events = List.new, bundles, add, hatSteps = List.new, score, group, player, onPanic;
var master = 0.90;

defs = [
    SynthDef(\bkKick, { |out = 0, amp = 0.7, freq = 48, warp = 4.8, pan = 0|
        var table = LocalBuf.newFrom(kickTable);
        var pitch = freq + EnvGen.ar(Env([94, 16, 0], [0.004, 0.036], -6));
        var x = SinOsc.ar(pitch, SinOsc.ar(pitch * 1.51) * 0.18);
        var z = (3 * x) + (warp * x.cubed);
        var shaped = Shaper.ar(table, (z / 10).clip2(1));
        var knock = EnvGen.ar(Env.perc(0.0009, 0.082, 1, -3));
        var env = EnvGen.ar(Env.perc(0.0015, 0.305, 1, -5), doneAction: 2);
        output.(out, ((x * 0.72) + (shaped * knock * 0.83)) * env, pan, amp);
    }),

    SynthDef(\bkSnare, { |out = 0, amp = 0.55, freq = 179, strike = 0.38, pan = -0.10,
        wireBus = 0, wireSend = 0, wireNoise = 1|
        // Fixed circular membrane. Frequencies use J_m zeros; strike position
        // blends the signed mode responses at radii 0.24 and 0.68 of the head.
        var modes = [[0, 2.40483], [1, 3.83171], [2, 5.13562], [0, 5.52008],
            [3, 6.38016], [1, 7.01559], [2, 8.41724]];
        var bend = 1 + EnvGen.ar(Env.perc(0.0005, 0.031, 0.22, -5));
        var head = Mix.fill(modes.size, { |i|
            var order = modes[i][0], root = modes[i][1], ratio = root / 2.40483;
            var inner = cylJ.(order, 0.24 * root), outer = cylJ.(order, 0.68 * root);
            var weight = inner + ((outer - inner) * strike);
            SinOsc.ar(freq * ratio * bend) * weight
                * EnvGen.ar(Env.perc(0.001, 0.17 / ratio.sqrt))
        });
        var noise = WhiteNoise.ar;
        var wires = (BPF.ar(noise, 2280, 0.95) + (BPF.ar(noise, 5480, 0.72) * 0.72))
            * EnvGen.ar(Env.perc(0.0016, 0.157 + (strike * 0.036), 1, -4));
        var hit = ((head * 0.90) + (wires * 2.0 * wireNoise)).softclip;
        var walls = DelayN.ar(hit, 0.019, 0.014) * 0.13;
        Line.kr(0, 1, 0.24, doneAction: 2);
        output.(out, hit + walls, pan, amp);
        OffsetOut.ar(wireBus, head * amp * wireSend);
    }),

    SynthDef(\bkRim, { |out = 0, amp = 0.4, freq = 735, pan = -0.38|
        // Fixed annulus, radius ratio 0.4. Roots solve
        // J_m(x)Y_m(0.4x) - Y_m(x)J_m(0.4x) = 0 (orders 0, 1 and 2).
        var roots = [5.183072, 5.391181, 5.965934, 10.443247, 10.894432, 15.688425];
        var ring = Mix.fill(roots.size, { |i|
            SinOsc.ar(freq * (roots[i] / roots[0]), 0,
                [0.49, 0.21, 0.17, 0.31, 0.18, 0.12][i])
                * EnvGen.ar(Env.perc(0.0006, [0.052, 0.036, 0.029, 0.021, 0.018, 0.012][i]))
        });
        Line.kr(0, 1, 0.06, doneAction: 2);
        output.(out, ring, pan, amp);
    }),

    SynthDef(\bkTom, { |out = 0, amp = 0.55, freq = 136, decay = 0.42, pan = 0|
        // Spherical Bessel j_0, j_1, j_2 and j_3 roots give this imaginary
        // hollow drum its partials. Higher modes lose energy sooner.
        var roots = [pi, 4.493409, 5.763459, 2pi, 6.987932, 7.725252, 9.095011];
        var bend = 1 + EnvGen.ar(Env.perc(0.0004, 0.065, 0.32, -4));
        var shell = Mix.fill(roots.size, { |i|
            var ratio = roots[i] / pi;
            SinOsc.ar(freq * ratio * bend, 0, [0.69, 0.31, 0.19, 0.15, 0.09, 0.08, 0.07][i])
                * EnvGen.ar(Env.perc(0.0016, decay / ratio))
        });
        Line.kr(0, 1, decay + 0.01, doneAction: 2);
        output.(out, shell.tanh, pan, amp);
    }),

    SynthDef(\bkHat, { |out = 0, amp = 0.21, open = 0, chokeAfter = 1, pan = 0.29|
        // I_n(k)/I_0(k) are the relative sidebands of exp(k*cos(theta)).
        // Broader sidebands and a longer release open the same pair of hats.
        var comb = Mix.fill(6, { |n|
            var closed = modI.(n, 1.5) / modI.(0, 1.5);
            var wide = modI.(n, 5.0) / modI.(0, 5.0);
            var weight = closed + ((wide - closed) * open);
            Mix.fill(2, { |band|
                var carrier = [7187, 8723][band], gap = [851, 1153][band];
                var pair = SinOsc.ar(carrier + (n * gap), n * 0.73);
                if(n > 0) { pair = pair + SinOsc.ar(carrier - (n * gap), n * 0.73) };
                pair * weight
            })
        });
        var air = HPF.ar(WhiteNoise.ar, 6600);
        var duration = 0.055 + (open * 0.37);
        var release = EnvGen.ar(Env.perc(0.0008, duration, 1, -5), doneAction: 2);
        var pedal = EnvGen.ar(Env.linen(0.0002, chokeAfter, 0.009));
        output.(out, ((comb * 0.14) + (air * 0.42)) * release * pedal, pan, amp);
    }),

    SynthDef(\bkRide, { |out = 0, amp = 0.23, bell = 0.4, pan = -0.29|
        // Signed J_n(beta) coefficients of a phase-modulated carrier. The
        // spectrum relaxes from a wide strike to a narrower ringing bell.
        var change = EnvGen.ar(Env.perc(0.0005, 0.19, 1, -3));
        var metal = Mix.fill(15, { |i|
            var n = i - 7, narrow = cylJ.(n, 1.55), wide = cylJ.(n, 4.8);
            var weight = narrow + ((wide - narrow) * change);
            SinOsc.ar(2897 + (n * 941), n * 0.37) * weight
        });
        var ping = SinOsc.ar(2311) * bell * EnvGen.ar(Env.perc(0.001, 0.31));
        var env = EnvGen.ar(Env.perc(0.0015, 0.91, 1, -5), doneAction: 2);
        output.(out, ((metal * 0.48) + ping) * env, pan, amp);
    }),

    SynthDef(\bkCrash, { |out = 0, amp = 0.35, decay = 1.75, pan = 0.10|
        // A normalized modified Bessel K_0 decay for each band. The top
        // bands travel further along the curve and die away earlier.
        var table = LocalBuf.newFrom(crashDecay);
        var time = Line.ar(0, 1, decay);
        var noise = WhiteNoise.ar;
        var bands = Mix.fill(9, { |i|
            var f = [1049, 1597, 2417, 3271, 4481, 5791, 7147, 9397, 11443][i];
            var index = (time * (0.84 + (0.105 * i))).clip(0, 1) * 256;
            var weight = BufRd.ar(1, table, index, 0, 2);
            var grit = BPF.ar(noise, f, 0.28) * 0.88;
            (grit + SinOsc.ar(f, i * 0.87, 0.085)) * weight
        });
        var env = EnvGen.ar(Env.linen(0.004, decay - 0.09, 0.086), doneAction: 2);
        output.(out, ((bands * 0.60).tanh / 0.60) * env, pan, amp);
    })
];

add = { |bar, step, instrument, level, controls = #[]|
    var lag = if(step.floor.asInteger.odd, 0.075, 0); // Light sixteenth swing.
    events.add([(bar * 16 + step + lag) * beat / 4, instrument, [\amp, level * master] ++ controls]);
};

// A two-bar kick phrase from the Bessel comparison anchors the variations.
8.do { |bar|
    var kicks = [[0, 5.5, 10], [0, 6, 9.5, 14], [0, 5.5, 10, 14.5], [0, 6, 10],
        [0, 5.5, 10], [0, 6, 9.5, 14], [0, 5.5, 10, 15], [0, 6]][bar];
    var hats = if(bar < 4, [0, 2, 4, 6, 8, 10, 12, 14], [2, 6, 10, 14]);
    var opens = [[14], [], [6], [14], [], [14], [6], []][bar];
    kicks.do { |step, i| add.(bar, step, \bkKick, [0.82, 0.62, 0.72, 0.57][i]) };
    if(bar == 7) { hats = [2, 6] };
    if(bar == 1 or: { bar == 5 }) { hats = (hats ++ [13, 15]).sort };
    hats.do { |step|
        hatSteps.add([bar, step, opens.includes(step).asInteger,
            if(step.asInteger.odd, 0.12, if(step % 4 == 0, 0.32, 0.24))])
    };
    add.(bar, 4.05, \bkSnare, 0.66, [\strike, 0.31]);
    if(bar != 7) { add.(bar, 12.05, \bkSnare, 0.72, [\strike, 0.46]) };
    if([1, 2, 5].includes(bar)) { add.(bar, 11, \bkSnare, 0.16, [\strike, 0.84]) };
    if([0, 2, 4, 6].includes(bar)) { add.(bar, 7, \bkRim, 0.32) };
    if([1, 5].includes(bar)) { add.(bar, 15.5, \bkRim, 0.23, [\freq, 891]) };
    if(bar >= 4) {
        (if(bar == 7, [0, 3], [0, 3, 6, 8, 11, 14])).do { |step, i|
            add.(bar, step, \bkRide, [0.31, 0.15, 0.20, 0.26, 0.14, 0.21][i],
                [\bell, if(step == 0, 0.72, 0.24)])
        }
    };
};
hatSteps.do { |hit, i|
    var bar = hit[0], step = hit[1], next = hatSteps.at(i + 1);
    var choke = if(next.isNil, 1, {
        var distance = ((next[0] - bar) * 16) + next[1] - step;
        var swing = (next[1].asInteger.odd.asInteger - step.asInteger.odd.asInteger) * 0.075;
        ((distance + swing) * beat / 4) - 0.006
    });
    add.(bar, step, \bkHat, hit[3], [\open, hit[2], \chokeAfter, choke])
};
[[3, 13.5, 173, -0.36, 0.48], [3, 15, 111, 0.34, 0.57],
 [7, 8, 184, -0.42, 0.59], [7, 10.5, 148, -0.15, 0.48],
 [7, 12, 121, 0.18, 0.63], [7, 14, 99, 0.42, 0.68]].do { |hit|
    add.(hit[0], hit[1], \bkTom, hit[4], [\freq, hit[2], \pan, hit[3]])
};
add.(4, 0, \bkCrash, 0.32, [\decay, 1.36, \pan, -0.15]);
add.(7, 15.25, \bkSnare, 0.22, [\strike, 0.72]);
add.(8, 0, \bkKick, 0.83);
add.(8, 0, \bkCrash, 0.50, [\decay, 2.0]);
bundles = events.asArray.sortBy(0).separate { |a, b| a[0] != b[0] };

case { materialOnly } {
    (defs: defs, events: events, lead: lead, endTime: endTime)
} { oscPath.notNil } {
    score = Score.new;
    defs.do { |def| score.add([0, [\d_recv, def.asBytes]]) };
    bundles.do { |bundle|
        score.add([lead + bundle[0][0]] ++ bundle.collect { |hit|
            [\s_new, hit[1], -1, 0, 1] ++ hit[2]
        })
    };
    score.add([lead + endTime, [\c_set, 0, 0]]);
    score.sort.write(oscPath);
    0.exit;
} { true } {
    ~besselKitStop.value;
    onPanic = { player.stop; group = nil; CmdPeriod.remove(onPanic) };
    ~besselKitStop = {
        player.stop;
        if(group.notNil and: { s.serverRunning }) {
            var oldGroup = group;
            s.bind { oldGroup.free };
            group = nil;
        };
        CmdPeriod.remove(onPanic);
    };
    CmdPeriod.add(onPanic);
    player = Routine {
        s.bootSync;
        defs.do(_.add);
        s.sync;
        group = Group.new(s);
        s.sync;
        lead.wait;
        bundles.do { |bundle, i|
            var next = if(i + 1 < bundles.size, { bundles[i + 1][0][0] }, { endTime });
            s.bind { bundle.do { |hit| Synth(hit[1], hit[2], group) } };
            (next - bundle[0][0]).wait;
        };
        group.free; group = nil;
        CmdPeriod.remove(onPanic);
    }.play(SystemClock);
};
)
