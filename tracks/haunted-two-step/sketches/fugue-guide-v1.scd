// Composition guide only. No EBow engine/sample or guitar simulation yet.
// HTS_FUGUE_OSC; HTS_FUGUE_DRUMS points to the retained sparse drum source.
(
var track=thisProcess.nowExecutingPath.dirname.dirname;
var output="HTS_FUGUE_OSC".getenv,source="HTS_FUGUE_DRUMS".getenv;
var trace="HTS_FUGUE_TRACE".getenv,beat=60/132,lead=0.35;
var finish=lead+(128*beat)+7.2,rows=List.new,events=List.new,serial=5000;
var add,note,score,definitions;
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_FUGUE_OSC and HTS_FUGUE_DRUMS").throw};
if(File.exists(source).not) {Error("Missing retained sparse groove").throw};
(track+/+"parts/full-draft-voices-v1.scd").load;
(track+/+"parts/fugue-v1-data.scd").load;
definitions=[
    SynthDef(\htsFugueGuideV1,{ |out=16,freq=440,seconds=1,amp=0.12,pan=0|
        // The existing round voice's sine/second-harmonic core, sustained for
        // the written note. Equal plain tone across voices exposes the writing.
        var core=SinOsc.ar(freq)+SinOsc.ar(freq*2,0,0.19);
        var env=EnvGen.ar(Env([0,1,0.90,0],
            [0.035,(seconds-0.095).max(0.03),0.06],[1,-1,-4]),doneAction:2);
        Out.ar(out,Pan2.ar(core*env*amp,pan));
    }),
    SynthDef(\htsFugueCollectV1,{ |out=26|
        var upper=In.ar(16,2),middle=In.ar(18,2),lower=In.ar(20,2);
        Out.ar(out,upper+middle+lower);
    }),
    SynthDef(\htsFuguePrintV1,{ |out=0,duration=65.7|
        var d=LeakDC.ar(In.ar(22,2)),music=LeakDC.ar(In.ar(32,2)),fade;
        fade=EnvGen.kr(Env([1,1,0,0],[(duration-1.2).max(0.1),0.65,0.55],[0,-4,0]));
        Out.ar(out,(d+music)*fade);
        Out.ar(out+2,d*fade);
        Out.ar(out+4,music*fade);
        Out.ar(out+6,In.ar(16,2)*fade);
        Out.ar(out+8,In.ar(18,2)*fade);
        Out.ar(out+10,In.ar(20,2)*fade);
    })
];
add={ |time,msg| rows.add([time,msg]) };
note={ |position,name,args|
    serial=serial+1;
    add.(lead+(position*beat),[\s_new,name,serial,0,1000]++args);
};
(~htsFullDefinitions++definitions).do { |d| add.(0,[\d_recv,d.asBytes]) };
add.(0,[\b_allocRead,12,source]);
add.(0.02,[\g_new,1000,0,0]);
add.(0.04,[\s_new,\htsFugueCollectV1,1001,1,1000]);
add.(0.04,[\s_new,\htsFullMusicWearV1,1002,1,1000]);
add.(0.04,[\s_new,\htsFuguePrintV1,1003,1,1000,\duration,finish-0.04]);
~htsFugueNotes.do { |n|
    note.(n[0],\htsFugueGuideV1,[\out,16+(n[1]*2),\freq,n[2].midicps,
        \seconds,n[3]*beat,\amp,[0.115,0.125,0.15][n[1]],\pan,[-0.25,0.20,0][n[1]]]);
    events.add([lead+(n[0]*beat),n[0],n[1],n[2],n[3]]);
};
// Exact sparse eight-bar groove, quieter under the new three-part writing.
4.do { |cycle|
    var start=cycle*32,hold=if(cycle==3,32*beat+6.9,32*beat);
    note.(start,\htsFullGrooveV1,[\out,22,\buf,12,\amp,0.52,\position,0.35,
        \hold,hold,\cutoff,14000]);
};
add.(finish-0.08,[\n_free,1000]);
add.(finish-0.04,[\b_free,12]);
add.(finish,[0]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
if(trace.notNil) {
    File.use(trace,"w",{ |file|
        file.write("seconds\tbeat\tvoice\tmidi\tduration_beats\n");
        events.asArray.sort { |a,b| a[0]<b[0] }.do { |e| file.write(e.collect(_.asString).join(Char.tab)++"\n") };
    });
};
["HTS_FUGUE_V1_EXPORTED","bars",32,"notes",events.size,"duration",finish].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
