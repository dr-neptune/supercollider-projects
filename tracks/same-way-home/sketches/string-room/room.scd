// Bridge pickup and its room return. wetFor is the time before the closing fade.
(
SynthDef(\swhBridgeRoom, { |in = 24, out = 16, roomOut = 0, level = 1.86, wetFor = 22, fadeTime = 0.85|
    var dry = In.ar(in, 2);
    var send = LPF.ar(HPF.ar(dry, 215), 3300);
    var early = DelayC.ar(send, 0.2, [0.086, 0.118]) * 0.40
        + (DelayC.ar(send.reverse, 0.2, [0.157, 0.181]) * 0.28);
    var diffuse = AllpassC.ar(early, 0.04, [0.0191, 0.0263], 0.18);
    var tail = [[0.0437, 0.0531], [0.0611, 0.0473], [0.0577, 0.0713], [0.0791, 0.0667]].collect { |delays|
        CombC.ar(diffuse, 0.09, delays, 1.25)
    }.sum * 0.24;
    var reflected = early + LPF.ar(AllpassC.ar(tail, 0.05, [0.0337, 0.0247], 0.24), 2400);
    var centered = (reflected * 0.75) + (reflected.reverse * 0.25);
    var activity = Amplitude.kr((dry[0] + dry[1]) * 0.5, 0.009, 0.19);
    var duck = (1 + (activity * 46)).reciprocal;
    // The dry bridge strings can finish ringing after the room closes.
    var fade = EnvGen.kr(Env([1, 1, 0], [wetFor.max(0), fadeTime.max(0.01)], [0, -2]));
    // Match the look-ahead of the main mix's 10 ms limiter on the parallel return.
    var wet = DelayN.ar(centered * duck, 0.020, 0.020) * fade * level;
    Out.ar(out, dry);
    Out.ar(roomOut, wet);
})
)
