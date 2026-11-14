// Original procedural shaker, not a sample/transcription of the reference song.
// Exports a small score to merge with the retained sampled drum engine.
(
var output="HTS_SHAKER_OSC".getenv,trace="HTS_SHAKER_TRACE".getenv;
var rows=List.new,events=List.new,definition,score,beat=60/132;
try {
if(output.isNil) {Error("Set HTS_SHAKER_OSC").throw};
definition=SynthDef(\htsShakerV4,{ |out=16,send=20,amp=0.08,pan=0,seed=15000|
    var sand,grain,env,sound;
    RandSeed.ir(1,seed);
    sand=HPF.ar(WhiteNoise.ar,2300);
    grain=BPF.ar(WhiteNoise.ar,4600,0.65)*0.35;
    env=EnvGen.ar(Env([0,1,0.30,0.72,0.12,0],
        [0.002,0.006,0.005,0.013,0.026],[1,-2,1,-3,-5]),doneAction:2);
    sound=Pan2.ar(LPF.ar(sand+grain,7200)*env*amp,pan);
    Out.ar(out,sound);Out.ar(send,sound*0.035);
});
rows.add([0,[\d_recv,definition.asBytes]]);
128.do { |index|
    var bar=index.div(16),step=index%16;
    var position=index*0.25+if(index.odd,0.035,0);
    var accent=[1,0.30,0.66,0.38].wrapAt(step);
    var shift=if(step%4==0,0,[0,0.002,-0.001,0.003].wrapAt(step));
    var time=0.35+(position*beat)+shift;
    var level=0.105*accent*[1,0.96,1.03,0.94].wrapAt(bar);
    rows.add([time,[\s_new,\htsShakerV4,9000+index,0,1000,
        \amp,level,\pan,[-0.13,0.13].wrapAt(index),\seed,15000+index]]);
    events.add([time,position,level,shift]);
};
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
if(trace.notNil) {
    File.use(trace,"w",{ |f|
        f.write("seconds\tbeat\tamp\tshift_seconds\n");
        events.do { |e| f.write(e.collect(_.asString).join(Char.tab)++"\n") };
    });
};
["HTS_SHAKER_V4_EXPORTED","events",128,"swing",0.57,"bars",8].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
