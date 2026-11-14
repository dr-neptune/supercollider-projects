// Offline parallel body audition. Source8ch: reference/music/core/shaker pairs.
(
var output="HTS_BODY_OSC".getenv,source="HTS_BODY_SOURCE".getenv;
var seconds=("HTS_BODY_SECONDS".getenv ? "22.1354583333333").asFloat;
var rows=List.new,definition,score,setup=0.1,finish=setup+seconds+0.04;
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_BODY_OSC and HTS_BODY_SOURCE").throw};
definition=SynthDef(\htsDrumBodyV7,{ |buf=0,out=0,kitDb=4,shakerDb=6,bodyMix=0.65,sourceSeconds=22.1354583333333|
    var x=PlayBuf.ar(8,buf,BufRateScale.kr(buf));
    var reference=[x[0],x[1]],music=[x[2],x[3]],core=[x[4],x[5]],shaker=[x[6],x[7]];
    var band=LPF.ar(HPF.ar(core,85),2400);
    var detector=band[0].abs.max(band[1].abs);
    var compressed=Compander.ar(band,detector,0.035,1,0.28,0.012,0.16);
    var envelope=EnvGen.kr(Env([0,1,1,0],[0.02,sourceSeconds-0.1,0.08]));
    var body=((compressed*5).tanh/5)*2.8*bodyMix*envelope*kitDb.dbamp;
    var dry=core*kitDb.dbamp,s=shaker*(shakerDb+kitDb).dbamp;
    var drums=dry+s+body;
    Out.ar(out,music+drums);
    Out.ar(out+2,reference);
    Out.ar(out+4,music);
    Out.ar(out+6,dry);
    Out.ar(out+8,s);
    Out.ar(out+10,body);
    Out.ar(out+12,drums);
    Out.ar(out+14,music+dry+s);
});
rows.add([0,[\d_recv,definition.asBytes]]);
rows.add([0,[\b_allocRead,0,source]]);
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsDrumBodyV7,2000,0,1000,
    \kitDb,4,\shakerDb,6,\bodyMix,0.65,\sourceSeconds,seconds]]);
rows.add([setup+seconds+0.01,[\n_free,1000]]);
rows.add([setup+seconds+0.02,[\b_free,0]]);
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
["HTS_DRUM_BODY_V7_EXPORTED","kitDb",4,"extraShakerDb",6,"bodyMix",0.65,
    "setup",setup,"sourceSeconds",seconds,"finish",finish].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
