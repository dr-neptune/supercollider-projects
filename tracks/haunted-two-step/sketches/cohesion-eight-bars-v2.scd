// Eight-bar refrain alternative. Existing full-song draft stays untouched.
// HTS_COHESION_OSC, HTS_COHESION_DRUMS; optional HTS_COHESION_TRACE.
(
var track=thisProcess.nowExecutingPath.dirname.dirname;
var output="HTS_COHESION_OSC".getenv,source="HTS_COHESION_DRUMS".getenv;
var trace="HTS_COHESION_TRACE".getenv,beat=60/132,lead=0.35,finish=0.35+(32*60/132)+7.2;
var rows=List.new,events=List.new,serial=5000,score,paths,add,note;
var roots=[30,26,33,28];
var chords=[[54,57,61,64],[54,57,61,62],[56,57,61,64],[54,56,59,64]];
var arps=[[66,69,73,76,73,69],[66,69,74,73,69,66],
    [64,69,73,76,73,68],[64,68,71,76,71,68]];
// Repeated two-bar rhythmic sentence; bar starts stay anchored to the kick.
var onsets=[0,0.75,2.5,4,5.5,6.75],holds=[0.42,0.30,0.50,0.55,0.35,0.30];
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_COHESION_OSC and HTS_COHESION_DRUMS").throw};
(track+/+"parts/full-draft-voices-v1.scd").load;
(track+/+"parts/cohesion-voices-v2.scd").load;
paths=["private-tanzbar/kick.wav","prepared-v1/snare-air.wav","prepared-v1/snare-ghost.wav",
    "private-tanzbar/hat-tight.wav","private-tanzbar/hat-open.wav","private-tanzbar/rim.wav",
    "private-tanzbar/clap.wav","prepared-v1/break-tick.wav","prepared-v1/keys.wav",
    "prepared-v1/latch.wav","voice/vowel-uw.wav","voice/vowel-aa.wav"].collect { |p| track+/+"samples"+/+p };
paths=paths++[source];
paths.do { |p| if(File.exists(p).not) {Error("Missing sample: "++p).throw} };
add={ |time,msg| rows.add([time,msg]) };
note={ |position,name,args,role|
    serial=serial+1;
    add.(lead+(position*beat),[\s_new,name,serial,0,1000]++args);
    events.add([lead+(position*beat),position,name,role,args]);
};
(~htsFullDefinitions++~htsCohesionDefinitions).do { |d| add.(0,[\d_recv,d.asBytes]) };
paths.do { |p,i| add.(0,[\b_allocRead,i,p]) };
add.(0.02,[\g_new,1000,0,0]);
add.(0.04,[\s_new,\htsToneSpaceV2,1001,1,1000]);
add.(0.04,[\s_new,\htsFullDrumMixV1,1003,1,1000]);
add.(0.04,[\s_new,\htsFullMusicWearV1,1004,1,1000]);
add.(0.04,[\s_new,\htsFullDubV1,1005,1,1000]);
add.(0.04,[\s_new,\htsCohesionPrintV2,1006,1,1000,\duration,finish-0.04]);
note.(0,\htsFullGrooveV1,[\out,16,\buf,12,\amp,0.94,\position,0.35,
    \hold,finish-lead-0.15,\cutoff,14000],\sparseAcceptedDrums);
4.do { |field|
    var at=field*8;
    chords[field].do { |midi,index|
        // All dry pad energy releases before the next chord arrives.
        note.(at+(index*0.021),\htsPadV2,[\freq,midi.midicps,\hold,(8*beat)-0.75,
            \amp,0.044,\pan,[-0.35,0.28,-0.16,0.36][index],\seed,800+(field*4)+index],\harmony);
    };
    onsets.do { |offset,index|
        // Off-beat notes share the laid-back feel; downbeats remain clear.
        var drift=[0,0.026,0.014,0,0.022,0.032][index];
        note.(at+offset+(drift/beat),\htsArpV2,[\freq,arps[field][index].midicps,
            \hold,holds[index]*beat,\amp,[0.102,0.086,0.094,0.100,0.087,0.082][index],
            \seed,12000+(field*6)+index],\chordArpeggio);
    };
    // One root gesture per bar, plus a quiet fifth at the end of the field.
    [0,4].do { |offset|
        note.(at+offset,\htsBassV1,[\out,18,\freq,roots[field].midicps,\hold,1.65*beat,\amp,0.25],\bassRoot);
    };
    note.(at+6.5,\htsBassV1,[\out,18,\freq,(roots[field]+7).midicps,\hold,0.48*beat,\amp,0.14],\bassAnswer);
};
// Retain a selective dark drum throw, with less competing melodic feedback.
[[7,0.70],[23,0.65]].do { |a|
    add.(lead+(a[0]*beat),[\n_set,1005,\drumSend,a[1],\warp,0.26]);
    add.(lead+((a[0]+0.5)*beat),[\n_set,1005,\drumSend,0]);
};
add.(lead+(30.3*beat),[\n_set,1005,\musicSend,0.20,\warp,0.20]);
add.(lead+(31.2*beat),[\n_set,1005,\musicSend,0]);
add.(finish-0.08,[\n_free,1000]);
paths.size.do { |i| add.(finish-0.04,[\b_free,i]) };
add.(finish,[0]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
if(trace.notNil) {
    File.use(trace,"w",{ |file|
        file.write("seconds\tbeat\tsynth\trole\tcontrols\n");
        events.asArray.sort { |a,b| a[0]<b[0] }.do { |e| file.write(e.collect(_.asString).join(Char.tab)++"\n") };
    });
};
["HTS_COHESION_V2_EXPORTED","bars",8,"events",events.size,"duration",finish].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
