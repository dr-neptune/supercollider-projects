// Kick-only additive body/noise/decay audition over the accepted V4 recording.
// HTS_KICK_OSC, HTS_KICK_SOURCE (V4 stereo), HTS_KICK_SAMPLE (existing mono kick),
// HTS_KICK_CUES (derived actual V3 kick times/amps/rates/tails), HTS_KICK_TRACE.
// Six output channels: candidate, untouched V4, added kick treatment.
(
var output="HTS_KICK_OSC".getenv, source="HTS_KICK_SOURCE".getenv;
var sample="HTS_KICK_SAMPLE".getenv, cuePath="HTS_KICK_CUES".getenv;
var trace="HTS_KICK_TRACE".getenv, duration=22.096, setup=0.1;
var rows=List.new, cues, definitions, score, finish=setup+duration+0.04;
try {
if([output,source,sample,cuePath].any(_.isNil)) {
    Error("Set HTS_KICK_OSC, HTS_KICK_SOURCE, HTS_KICK_SAMPLE and HTS_KICK_CUES").throw;
};
[source,sample,cuePath].do { |path| if(File.exists(path).not) {Error("Missing "++path).throw} };
cues=thisProcess.interpreter.executeFile(cuePath);
definitions=[
    SynthDef(\htsKickFilthV5,{ |out=16,buf=1,amp=0.6,rate=0.98,tail=0.52,seed=71001,level=0.55|
        var raw,excite,modes,noise,noiseEnv,body,filter,arrival,envelope;
        RandSeed.ir(1,seed);
        raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate)*amp;
        // Reuse this recorded kick to excite its dirty, longer upper body.
        excite=raw*EnvGen.ar(Env.perc(0.0005,0.028,1,-5));
        modes=Mix(Ringz.ar(excite*0.09,[108,161,283]*rate,
            [1.20,0.80,0.50],[1,0.30,0.15]));
        noiseEnv=EnvGen.ar(Env.perc(0.002,0.15,1,-4));
        noise=BPF.ar(PinkNoise.ar(0.18)*amp,
            XLine.kr(1700,280,0.14),0.8)*noiseEnv;
        body=((HPF.ar(raw,75)*4.5)+(modes*2.6)+(noise*3.4)).tanh/3.2;
        filter=XLine.kr(1350,330,0.29);
        body=LPF.ar(HPF.ar(body,62),filter);
        // Keep the original onset; the extra rasp/body arrives 8 ms later.
        arrival=EnvGen.ar(Env([0,0,1],[0.008,0.004],[0,1]));
        envelope=EnvGen.ar(Env([1,1,0],[0.08,(tail-0.08).max(0.05)],[0,-1.8]),doneAction:2);
        Out.ar(out,Pan2.ar(LeakDC.ar(body)*arrival*envelope*level));
    }),
    SynthDef(\htsKickPrintV5,{ |buf=0,in=16,out=0,seconds=22.096|
        var dry=PlayBuf.ar(2,buf,BufRateScale.kr(buf));
        var layer=In.ar(in,2);
        var fade=EnvGen.kr(Env([1,1,0,0],[seconds-1.2,0.65,0.55],[0,-4,0]));
        layer=LeakDC.ar(layer)*fade;
        Out.ar(out,dry+layer);Out.ar(out+2,dry);Out.ar(out+4,layer);
    })
];
definitions.do { |definition| rows.add([0,[\d_recv,definition.asBytes]]) };
rows.add([0,[\b_allocRead,0,source]]);
rows.add([0,[\b_allocRead,1,sample]]);
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsKickPrintV5,2000,1,1000,\seconds,duration]]);
cues.do { |cue,index|
    if(cue[0]<0 or: {cue[0]>=(0.35+(32*60/132))}) {Error("Kick outside eight bars").throw};
    rows.add([setup+cue[0],[\s_new,\htsKickFilthV5,3000+index,0,1000,
        \amp,cue[1],\rate,cue[2],\tail,cue[3],\seed,71000+cue[4]]]);
};
rows.add([setup+duration+0.01,[\n_free,1000]]);
rows.add([setup+duration+0.02,[\b_free,0]]);
rows.add([setup+duration+0.02,[\b_free,1]]);
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(output,TempoClock.new(1));
if(trace.notNil) {
    File.use(trace,"w",{ |file|
        file.write("seconds\tamp\trate\ttail\tsourceNode\n");
        cues.do { |cue| file.write(cue.collect(_.asString).join(Char.tab)++"\n") };
    });
};
["HTS_FILTHY_KICK_V5_EXPORTED","kicks",cues.size,"setup",setup,
    "duration",duration,"finish",finish,"layerLevel",0.55].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
