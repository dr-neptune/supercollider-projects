// First complete musical draft. Offline only; earlier accepted sketches untouched.
// HTS_FULL_OSC / HTS_FULL_EVENTS; optional HTS_FULL_START_BAR=65 HTS_FULL_BARS=32.
(
var track=thisProcess.nowExecutingPath.dirname.dirname;
var output="HTS_FULL_OSC".getenv,trace="HTS_FULL_EVENTS".getenv;
var first=("HTS_FULL_START_BAR".getenv ? "1").asInteger-1;
var count=("HTS_FULL_BARS".getenv ? "128").asInteger;
var beat=60/132,lead=0.35,tail=7.2,startBeat=first*4,endBeat=(first+count)*4;
var duration=lead+(count*4*beat)+tail,rows=List.new,events=List.new,serial=5000;
var paths,add,note,control,melody,bass,groove,hit,chordAt,sectionAt,score,warpStart=288,warpEnd=352;
try {
if(output.isNil) {Error("HTS_FULL_OSC required for offline full draft").throw};
if(first<0 or: {count<1 or: {(first+count)>128}}) {Error("Invalid full-song passage").throw};
(track+/+"parts/full-draft-voices-v1.scd").load;
(track+/+"parts/full-draft-form-v1.scd").load;
paths=["private-tanzbar/kick.wav","prepared-v1/snare-air.wav",
    "prepared-v1/snare-ghost.wav","private-tanzbar/hat-tight.wav",
    "private-tanzbar/hat-open.wav","private-tanzbar/rim.wav",
    "private-tanzbar/clap.wav","prepared-v1/break-tick.wav",
    "prepared-v1/keys.wav","prepared-v1/latch.wav","voice/vowel-uw.wav",
    "voice/vowel-aa.wav","private-tanzbar/full-draft-accepted-drums.wav"].collect { |p| track+/+"samples"+/+p };
paths.do { |p| if(File.exists(p).not) {Error("Missing sample: "++p).throw} };
add={ |seconds,msg| rows.add([seconds,msg]) };
note={ |position,name,args,role|
    serial=serial+1;
    if(position>=startBeat and: {position<endBeat}) {
        add.(lead+((position-startBeat)*beat),[\s_new,name,serial,0,1000]++args);
        events.add([lead+((position-startBeat)*beat),position,name,role,args]);
    };
};
control={ |position,node,args|
    if(position>=startBeat and: {position<endBeat}) {
        add.(lead+((position-startBeat)*beat),[\n_set,node]++args);
        events.add([lead+((position-startBeat)*beat),position,\control,node,args]);
    };
};
sectionAt={ |position| ~htsFullSections.select { |s| position>=(s[0]*4) }.last[2] };
chordAt={ |position| ~htsFullHarmony.select { |h| position>=h[0] }.last };
melody={ |position,midi,hold=0.5,amp=0.085,pan= -0.12,role=\refrain|
    note.(position,\htsVoiceV1,[\out,18,\send,20,\freq,midi.midicps,
        \hold,hold*beat,\amp,amp,\pan,pan,\seed,12000+(position*17).round.asInteger],role);
};
bass={ |position,midi,hold=0.5,amp=0.25|
    note.(position,\htsBassV1,[\out,18,\freq,midi.midicps,\hold,hold*beat,\amp,amp],\bass);
};
groove={ |position,bars=8,level=1,cutoff=14000,sourcePosition=0.35|
    note.(position,\htsFullGrooveV1,[\out,16,\buf,12,\amp,level,
        \position,sourcePosition,\hold,bars*4*beat,\cutoff,cutoff],\acceptedGroove);
};
hit={ |position,buf,amp=0.25,hold=0.12,pan=0,rate=1|
    note.(position,\htsHitV1,[\out,22,\send,24,\buf,buf,\amp,amp,
        \hold,hold,\pan,pan,\rate,rate,\wet,0.06],\warpDrum);
    if(buf==0) {
        note.(position+0.008,\htsKickFilthV5,[\out,22,\buf,0,\amp,amp,
            \rate,rate,\tail,0.40,\level,0.55,\seed,71000+(position*7).round.asInteger],\warpKickBody);
    };
};
~htsFullDefinitions.do { |d| add.(0,[\d_recv,d.asBytes]) };
paths.do { |p,i| add.(0,[\b_allocRead,i,p]) };
add.(0.02,[\g_new,1000,0,0]);
add.(0.04,[\s_new,\htsToneSpaceV1,1001,1,1000,\in,18,\send,20,\out,26]);
add.(0.04,[\s_new,\htsDrumSpaceV1,1002,1,1000,\in,22,\send,24,\out,28]);
add.(0.04,[\s_new,\htsFullDrumMixV1,1003,1,1000,\in,16,\warpIn,28,\out,30,
    \mainGate,if(startBeat>=warpStart and: {startBeat<warpEnd},0,1)]);
add.(0.04,[\s_new,\htsFullMusicWearV1,1004,1,1000,\in,26,\out,32,
    \warp,if(startBeat>=warpStart and: {startBeat<warpEnd},1,0),
    \openness,if(startBeat>=128 and: {startBeat<192},1,0)]);
add.(0.04,[\s_new,\htsFullDubV1,1005,1,1000,\drumsIn,30,\musicIn,32,\out,34]);
add.(0.04,[\s_new,\htsFullPrintV1,1006,1,1000,\duration,duration-0.04]);

// The opening teaches the motif before the complete refrain arrives.
groove.(16,4,0.46,2600);
[[2,73,1.2],[5,68,1.3],[8,66,2.2],[18,73,1.4],[22,69,1.6],[27,66,2.6]].do { |n|
    melody.(n[0],n[1],n[2],0.060,-0.10,\introMotif);
};

~htsFullHarmony.do { |h,index|
    var position=h[0],span=h[3]*beat,style=sectionAt.(position);
    var level=h[4]*if(style==\warp,0.85,1);
    h[2].do { |midi,voice|
        note.(position+(voice*0.021),\htsChordV1,[\out,18,\send,20,
            \freq,midi.midicps,\hold,(span-0.75).max(0.25),\amp,0.052*level,
            \pan,[-0.35,0.28,-0.16,0.36].wrapAt(voice),\seed,800+(index*4)+voice],\harmony);
    };
};

// Three eight-bar waves in each refrain: statement, reply/development, arrival.
[[32,0],[64,1],[96,2],[192,1],[224,2],[256,3],[352,0],[384,2],[416,4]].do { |cycle|
    var start=cycle[0],variant=cycle[1],style=sectionAt.(start);
    groove.(start,8,if(style==\final,1.02,if(style==\developed,0.98,0.94)));
    ~htsFullMainMelody.do { |n,index|
        var pitch=n[1],hold=n[2],level=if(style==\final,0.096,0.086);
        if(variant==1 and: {[2,10,16].includes(index)}) {pitch=pitch+2};
        if(variant==2 and: {index==9}) {pitch=78;hold=1.6};
        if(variant==3 and: {[12,23].includes(index)}) {hold=hold*1.3};
        if(variant==4 and: {index>=20}) {hold=hold*1.25;level=0.102};
        melody.(start+n[0],pitch,hold,level,-0.12,\mainRefrain);
    };
    // Phrase-end answers sit in spaces, not on top of the complete tune.
    [[7.5,64],[15.75,66],[23.5,61]].do { |n,index|
        if(variant>0) {melody.(start+n[0],n[1],0.42,0.040,0.28,\refrainAnswer)};
    };
    [7,23].do { |offset|
        control.(start+offset,1005,[\drumSend,0.85,\warp,0.26,\level,1.8]);
        control.(start+offset+0.5,1005,[\drumSend,0]);
    };
    control.(start+30.3,1005,[\musicSend,0.85,\warp,0.70]);
    control.(start+31.2,1005,[\musicSend,0]);
};

// The open contrast has its own long line and a brighter relative-major centre.
control.(128,1004,[\openness,1]);
[128,160].do { |start,cycle|
    ~htsFullOpenMelody.do { |n,index|
        melody.(start+n[0],n[1]+if(cycle==1 and: {index==6},2,0),n[2],0.092,0.04,\openMelody);
    };
};
groove.(176,4,0.28,2300);
control.(187,1005,[\musicSend,0.75,\warp,0.45]);
control.(190,1005,[\musicSend,0]);
control.(192,1004,[\openness,0]);

// Bass has written destinations/inversions, with fewer, longer gestures in B/C.
128.do { |bar|
    var position=bar*4,style=sectionAt.(position),root=chordAt.(position)[1];
    if([\refrain,\developed,\final].includes(style)) {
        [[0,root,0.95,0.27],[1.75,root,0.45,0.21],[2.5,root+7,0.60,0.20],
         [3.5,if(bar.odd,root+12,root),0.30,0.17]].do { |n|
            bass.(position+n[0]+0.025,n[1],n[2],n[3]);
        };
    };
    if(style==\open) {
        bass.(position+0.05,root+12,2.6,0.20);
        if(bar.odd) {bass.(position+3.0,root+19,0.6,0.12)};
    };
    if(style==\intro and: {bar>=4}) {bass.(position,root,2.2,0.14)};
    if(style==\coda and: {bar<124}) {bass.(position+0.05,root,2.2,0.17)};
    if(style==\warp) {bass.(position+0.09,root,2.3,0.20)};
};

// Sudden change of scale at bar73; original sampled kick reinterpreted half-time.
control.(288,1003,[\mainGate,0]);
control.(288,1004,[\warp,1,\openness,0]);
control.(288,1005,[\level,0.08,\drumSend,0,\musicSend,0]);
16.do { |bar|
    var at=288+(bar*4),escape=bar>=12;
    hit.(at+[0.012,-0.006,0.018,0.004].wrapAt(bar),0,0.65,0.30,0,0.95);
    if(bar.odd) {hit.(at+3.25,0,0.42,0.25,0,0.98)};
    hit.(at+2.07,1,[0.44,0.34,0.50,0.39].wrapAt(bar),0.20,-0.06,0.91);
    hit.(at+2.09,6,0.10,0.17,0.12,0.89);
    [0.63,1.82,3.56].do { |offset,index|
        hit.(at+offset,if(index==1,8,3),[0.095,0.065,0.11].wrapAt(index),0.07,
            [-0.24,0.20,0.08].wrapAt(index),[0.82,1.07,0.94].wrapAt(bar+index));
    };
    if(escape) {
        [0.5,1.5,2.5,3.5].do { |offset|
            hit.(at+offset+0.025,3,0.08+(bar-12)*0.015,0.055,0.15,1);
        };
    };
};
// Crooked two-bar loops: a higher speaker, a lower shadow, an E anchor.
[288,296,304,312].do { |start,cycle|
    [[0.55,85,0.33],[1.45,80,0.25],[2.65,76,0.75],
     [4.55,85,0.30],[5.45,80,0.20],[6.45,76,0.44]].do { |n,index|
        melody.(start+n[0],n[1]+if(cycle.odd and: {index==0},-1,0),n[2],0.071,
            if(index.even,-0.12,0.16),\warpHighLoop);
    };
    [[3.45,64],[7.20,69]].do { |n|
        melody.(start+n[0],n[1],0.55,0.055,-0.16,\warpLowReply);
    };
};
// Deepest warp holds E while the bass/chords change their meaning underneath it.
melody.(320.5,76,5.6,0.080,0,\warpAnchor);
melody.(328.5,76,4.8,0.074,0,\warpAnchor);
[[321.5,84],[323,79],[324.5,84],[327.2,79],[329.5,84],[331,79],[333,76]].do { |n|
    melody.(n[0],n[1],0.32,0.055,0.10,\warpFragment);
};
// Last four bars recover the original contour and gradually reopen the image.
~htsFullMainMelody.select { |n| n[0]<16 }.do { |n|
    melody.(336+n[0],n[1],n[2]*1.12,0.088,-0.08,\warpEscape);
};
[[336,0.72],[340,0.48],[344,0.24],[348,0.08],[352,0]].do { |a|
    control.(a[0],1004,[\warp,a[1]]);
};
control.(344,1005,[\level,0.6,\musicSend,0.4]);
control.(348,1005,[\level,1.1,\musicSend,0]);
control.(352,1003,[\mainGate,1]);
control.(352,1005,[\level,1.8,\warp,0.18]);

// Coda: finish a statement, then leave a modest unresolved upper afterimage.
groove.(448,8,0.68,7000);
~htsFullMainMelody.do { |n,index|
    if(index<21) {melody.(448+n[0],n[1],n[2]*1.18,0.076,-0.12,\codaMelody)};
};
[[480.5,73,3.6],[486.5,68,3.3],[492.5,66,4.4],[500.5,64,2.5],[504.5,66,3.7]].do { |n|
    melody.(n[0],n[1],n[2],0.060,-0.07,\codaAfterimage);
};
control.(503.5,1005,[\musicSend,0.65,\warp,0.5]);
control.(507,1005,[\musicSend,0]);

add.(duration-0.08,[\n_free,1000]);
paths.size.do { |i| add.(duration-0.04,[\b_free,i]) };
add.(duration,[0]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(output,TempoClock.new(1));
if(trace.notNil) {
    File.use(trace,"w",{ |file|
        file.write("seconds\tsourceBeat\tsynth\trole\tcontrols\n");
        events.asArray.sort { |a,b| a[0]<b[0] }.do { |e| file.write(e.collect(_.asString).join(Char.tab)++"\n") };
    });
};
["HTS_FULL_V1_EXPORTED","startBar",first+1,"bars",count,"events",events.size,
    "duration",duration,"warpFullSeconds",lead+(288*beat),"returnFullSeconds",lead+(352*beat)].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
