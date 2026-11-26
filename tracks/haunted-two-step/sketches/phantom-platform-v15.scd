// Stereo room audition. The channels in the source are reference, kit, fugue
// body, printed fugue effects, shared room, Rainbow return and phrase send.
(
var output="HTS_PLATFORM_OSC".getenv, source="HTS_PLATFORM_SOURCE".getenv;
var seconds="HTS_PLATFORM_SECONDS".getenv.asFloat, rows=List.new, def, score;
try {
    def=SynthDef(\htsPlatformV15, {
        var src=PlayBuf.ar(13,0,BufRateScale.kr(0)), beat=60/132;
        var ref=src[0..1], drums=src[2..3], body=LPF.ar(src[4..5],14000);
        var printed=LPF.ar(src[6..7],14000), room=src[8..9], rainbow=src[10..11];
        var phrase=src[12], send, near, far, air, result;
        // A little light from the percussion is enough to locate the reflections.
        send=HPF.ar(body,190)+(HPF.ar(drums,850)*0.15);
        near=DelayN.ar(send,0.1,[0.048,0.075])*[0.13,0.08];
        // Only the ends of selected notes throw echoes along the platform.
        far=DelayC.ar(send*phrase,0.65,beat*0.75)*[0.44,0.15]
           +DelayC.ar(send.reverse*phrase,0.65,beat*1.25)*[0.12,0.32];
        air=JPverb.ar(DelayN.ar(send*(0.14+(0.50*phrase)),0.1,0.039),
            1.35,0.42,1.4,modDepth:0,low:0.35,high:0.7);
        air=HPF.ar(LPF.ar(air,7600),200)*0.55;
        result=ref+(printed*((-8).dbamp-1))+(room*((-9).dbamp-1))
            +(rainbow*((-3.5).dbamp-1))+near+far+air;
        OffsetOut.ar(0,ref++result++(body+printed+drums+room+rainbow)++(near+far+air));
    });
    rows.add([0,[\d_recv,def.asBytes]]);
    rows.add([0,[\b_allocRead,0,source]]);
    rows.add([0.02,[\g_new,1000,0,0]]);
    rows.add([0.1,[\s_new,def.name,1001,0,1000]]);
    rows.add([0.1+seconds+0.012,[\n_free,1000]]);
    rows.add([0.1+seconds+0.024,[\b_free,0]]);
    rows.add([0.1+seconds+0.048,[0]]);
    score=Score.new; score.score=rows.asArray; score.sort;
    score.write(output,TempoClock.new(1)); 0.exit;
} { |error| error.reportError; 1.exit };
)
