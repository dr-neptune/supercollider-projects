// Source improvement audition; stereo recorded harp, measured-root playback.
// HTS_HARP11_OSC/DIR/NOTES/SECONDS. Buffers0old,1bed,2E5,3G5,4B5,5D6.
(
var output="HTS_HARP11_OSC".getenv,dir="HTS_HARP11_DIR".getenv;
var notePath="HTS_HARP11_NOTES".getenv,seconds=("HTS_HARP11_SECONDS".getenv ? "15.54545833333").asFloat;
var rows=List.new,defs,notes,score,setup=0.1,finish=setup+seconds+0.04;
try {
if(output.isNil or: {dir.isNil or: {notePath.isNil}}) {Error("Use render-interlude-quality-v11.py").throw};
notes=thisProcess.interpreter.executeFile(notePath);
defs=[
    SynthDef(\htsRecordedHarpV11,{ |buf=2,out=16,rate=1,amp=1,sourceSeconds=5|
        var duration=sourceSeconds/rate;
        var x=PlayBuf.ar(2,buf,BufRateScale.kr(buf)*rate);
        var env=EnvGen.ar(Env.linen(0.001,duration-0.031,0.03),doneAction:2);
        OffsetOut.ar(out,LPF.ar(HPF.ar(x,70),8500)*env*amp);
    }),
    SynthDef(\htsReverseStringV11,{ |buf=3,out=18,rate=1,hold=1.15|
        var x=PlayBuf.ar(2,buf,BufRateScale.kr(buf)*rate.neg,1,BufSampleRate.kr(buf));
        var env=EnvGen.ar(Env([0,0.35,1,0],[hold*0.75,hold*0.2,hold*0.05],[2,1,-4]),doneAction:2);
        OffsetOut.ar(out,LPF.ar(HPF.ar(x,180),7500)*env);
    }),
    SynthDef(\htsHarpPrintV11,{ |out=0|
        var old=PlayBuf.ar(2,0,BufRateScale.kr(0)),bed=PlayBuf.ar(2,1,BufRateScale.kr(1));
        var dry=In.ar(16,2),reverse=In.ar(18,2),room;
        room=JPverb.ar(DelayC.ar(dry,0.05,0.012),0.75,0.65,0.7,
            earlyDiff:0.8,modDepth:0.01,modFreq:0.15,low:0.2,high:0.55);
        room=LPF.ar(HPF.ar(room,180),6500);
        Out.ar(out,old);Out.ar(out+2,bed);Out.ar(out+4,dry);
        Out.ar(out+6,room);Out.ar(out+8,reverse);
    })
];
defs.do { |d| rows.add([0,[\d_recv,d.asBytes]]) };
["old","bed","KSHarp_E5_mf","KSHarp_G5_mf","KSHarp_B5_mf","KSHarp_D6_mf"].do { |name,i|
    rows.add([0,[\b_allocRead,i,dir+/+(name++".wav")]])
};
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsHarpPrintV11,2000,1,1000]]);
notes.do { |n,i|
    rows.add([setup+n[0],[\s_new,\htsRecordedHarpV11,2100+i,0,1000,
        \buf,n[1],\rate,n[2],\sourceSeconds,n[3],\amp,n[4]]])
};
rows.add([setup+(4*60/132*4)-1.15,[\s_new,\htsReverseStringV11,2200,0,1000,
    \buf,3,\rate,(78.midicps/781.55560),\hold,1.15]]);
rows.add([setup+seconds+0.01,[\n_free,1000]]);
6.do { |i| rows.add([setup+seconds+0.02,[\b_free,i]]) };
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
["HTS_HARP_QUALITY_V11_EXPORTED","notes",notes.size,"seconds",seconds,
    "roomT60",0.75,"predelay",0.012,"buffers",6].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
