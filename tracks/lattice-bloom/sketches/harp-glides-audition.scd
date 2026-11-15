// Isolated gesture correction. Bars73–84; common pre-roll73–76 removed.
// control = previous individual plucks, candidate = sweeps and rolled chords.
// LB_HARP_SCORE_OSC required; LB_HARP_VARIANT=control|candidate, LB_HARP_SOLO=0|1.
(
var directory=thisProcess.nowExecutingPath.dirname,track=directory.dirname;
var output="LB_HARP_SCORE_OSC".getenv,variant="LB_HARP_VARIANT".getenv ? "candidate";
var solo="LB_HARP_SOLO".getenv=="1",candidate,base,rows=List.new,harps=List.new;
var mapping=List.new,definitions,master,serial=12000,beat=60/72,leadIn=0.35;
var startBar=72,barCount=12,harpStartBar=72,harpBus=32,group=1000;
var gestures,emit;
var value,sourceRows,removed=List.new,previousSetup=~lbBloomSetupOnly,previousEdition=~lbBloomEdition;
if(output.isNil) {Error("LB_HARP_SCORE_OSC required: this sketch only exports offline scores").throw};
if((variant=="control" or: {variant=="candidate"}).not) {Error("Choose control or candidate").throw};
if(solo and: {variant=="control"}) {Error("The harp solo belongs to the candidate").throw};
candidate=variant=="candidate";
~lbBloomSetupOnly=true;~lbBloomEdition=\ecology;
{(track+/+"score.scd").load}.protect {
    ~lbBloomSetupOnly=previousSetup;~lbBloomEdition=previousEdition;
};
File.readAllString(track+/+"samples/harp-v1/map.tsv").split(Char.nl).do { |line|
    var f=line.split(Char.tab);
    if(f.size>=2 and: {f[0].endsWith(".wav")}) {
        var pitch=f[1].asInteger,path=track+/+"samples/harp-v1"+/+f[0];
        var hz=if(f.size>=3,{f[2].asFloat},{pitch.midicps});
        if(File.exists(path).not or: {hz<=0}) {Error("Invalid harp mapping: "++line).throw};
        mapping.add((path:path,pitch:pitch,hz:hz,buffer:100+mapping.size));
    };
};
if(mapping.isEmpty) {Error("No harp samples").throw};
File.readAllString(track+/+"docs/harp-build-trace.tsv").split(Char.nl).do { |line|
    var f=line.split(Char.tab);
    if(f.size==6 and: {f[1]=="/h"}) {
        var frame=f[0].asInteger,degree=f[2].asInteger,stage=f[3].asInteger;
        var release=f[4].asInteger,voice=f[5].asInteger;
        if(frame<0 or: {frame>=256 or: {stage<0 or: {stage>3 or: {release<=0}}}}) {
            Error("Invalid native harp event: "++line).throw
        };
        if(frame>=64 and: {frame<192}) {harps.add((frame:frame,degree:degree,stage:stage,release:release,voice:voice))};
    };
};
if(harps.isEmpty) {Error("Compile the native harp grid first").throw};
definitions=[
    SynthDef(\lbHarpBuildPluck,{ |out=32,buf=100,midi=72,rootHz=523.2511,amp=0.08,
        pan=0,span=3,cutoff=4800|
        var ratio=midi.midicps/rootHz,speed=BufRateScale.kr(buf)*ratio;
        var raw=PlayBuf.ar(2,buf,speed,doneAction:2);
        // A short safety fade keeps the recorded attack; long natural decays overlap.
        var release=(BufDur.kr(buf)/ratio-span-0.003).max(0.7);
        var env=EnvGen.ar(Env.linen(0.003,span.max(0.05),release,1,-3),doneAction:2);
        var sound=LPF.ar(HPF.ar(LeakDC.ar(raw),85),cutoff);
        // Preserve the source stereo: some pairs cancel substantially when summed.
        Out.ar(out,Balance2.ar(sound[0],sound[1],pan)*amp*3*env);
    }),
    SynthDef(\lbHarpBuildReflections,{ |in=32,out=20,diagnostic=6|
        var direct=In.ar(in,2);
        // Two quiet tempo-related reflections; no feedback ostinato.
        var soft=LPF.ar(HPF.ar(direct,240),2100);
        var one=DelayC.ar(soft.reverse,2,0.625)*0.14;
        var two=DelayC.ar(soft,2,1.4583333)*0.055;
        var sound=direct+one+two;
        Out.ar(out,sound);Out.ar(diagnostic,sound);
    })
];
base=~lbBloomMakeScore.(startBar,barCount);sourceRows=base.score;
value={ |message,key| message[message.indexOf(key)+1] };
master=sourceRows.detect { |r| r[1][0]==\s_new and: {r[1][1]==\lbBloomSpace} }[1][2];
sourceRows.do { |row|
    var message=row[1].copy,keep=true;
    if(message[0]==\s_new) {
        if(message[1]==\lbBloomSpace) {
            message[message.indexOf(\dryOut)+1]=2;
            message[message.indexOf(\wetOut)+1]=4;
        } {
            if(solo) {removed.add(message[2]);keep=false};
        };
    };
    // Use the preceding audition's pad retreat in both variants.
    if(message[0]==\n_set and: {message[1]==master and: {message.includes(\padLevel)}}) {
        var localBar=startBar+((row[0]-leadIn)/(4*beat))-harpStartBar;
        var amount=if(localBar>=8,{0.82},{if(localBar>=4,0.94,1)});
        message[message.indexOf(\padLevel)+1]=value.(message,\padLevel)*amount;
    };
    if(solo and: {message[0]==\n_set and: {removed.includes(message[1])}}) {keep=false};
    if(keep) {rows.add([row[0],message])};
};
if(true) {
    definitions.do { |def| rows.add([0,[\d_recv,def.asBytes]]) };
    mapping.do { |m| rows.add([0.01,[\b_allocRead,m[\buffer],m[\path]]]) };
    rows.add([0.035,[\s_new,\lbHarpBuildReflections,11999,1,group,\in,harpBus,\out,20,\diagnostic,6]]);
    // Shape presence, not harmony or glass attack placement.
    [[76,0.96*0.94]].do { |point|
        rows.add([leadIn+((point[0]-startBar)*4*beat),[\n_set,master,\padLevel,point[1]]]);
    };
    emit={ |time,pitch,amplitude,pan,span,gesture,index|
        var sample=mapping.minItem { |m| (m[\pitch]-pitch).abs };
        if((sample[\pitch]-pitch).abs>3) {Error("Harp transposition exceeds three semitones").throw};
        serial=serial+1;
        rows.add([time,[\s_new,\lbHarpBuildPluck,serial,0,group,\out,harpBus,
            \buf,sample[\buffer],\rootHz,sample[\hz],\midi,pitch,\amp,amplitude,
            \pan,pan,\span,span,\cutoff,4800]]);
        ["LB_HARP_GESTURE_NOTE",gesture,index,time,pitch,amplitude,sample[\pitch]].postln;
    };
    if(candidate.not) {
        harps.do { |event|
            var degree=event[\degree],stage=event[\stage],voice=event[\voice];
            var pitch=68+[0,2,4,6,7,9,11].wrapAt(degree)+(12*degree.div(7));
            var time=leadIn+((harpStartBar-startBar)*4*beat)+(event[\frame]*beat/4);
            var amplitude=[0.060,0.086,0.170,0.122][stage]*if(voice==0,1,0.55);
            var pan=((pitch-75)/12).clip(-0.6,0.6)*[0.35,0.50,0.70,0.60][stage];
            if(voice==1) {pan=pan.neg*0.8};
            emit.(time,pitch,amplitude,pan,event[\release]*beat/4,"old-pluck",event[\frame]);
        };
    } {
        // One hand-shaped gesture rather than another repeating note lane.
        // Pitches are common-tone voicings/pentatonic runs in the existing field.
        // Harp positions are written orchestration; the accepted melody and pad
        // movement still use their existing native Orca traces unchanged.
        gestures=[
            (name:"opening-roll",at:0.8,span:0.42,pitches:[70,72,77,82],amp:0.115,hold:4.5),
            (name:"first-upward-glide",at:6.5,span:0.92,pitches:[68,70,72,75,77,80,82,84],amp:0.105,hold:3.2),
            (name:"answering-chord",at:11.0,span:0.32,pitches:[82,79,75,72,70],amp:0.125,hold:5),
            // Begin ahead of the bloom; arrive in its upper register as it opens.
            (name:"bloom-glide",at:15.3,span:1.18,pitches:[68,70,72,75,77,80,82,84,87,89],amp:0.145,hold:4.5),
            (name:"bloom-rolled-chord",at:17.1,span:0.36,pitches:[67,70,72,79,82,84],amp:0.148,hold:6),
            (name:"returning-glide",at:23.0,span:1.05,pitches:[87,84,82,80,77,75,72,70],amp:0.125,hold:4),
            (name:"open-final-chord",at:28.0,span:0.48,pitches:[70,72,79,82,84],amp:0.125,hold:6)
        ];
        gestures.do { |g|
            var count=g[\pitches].size;
            g[\pitches].do { |pitch,i|
                var position=i/(count-1),offset=position.pow(0.86)*g[\span];
                var time=leadIn+(4*4*beat)+(g[\at]*beat)+offset;
                var shape=0.72+(0.28*sin(position*pi));
                var pan=((pitch-78)/20).clip(-0.6,0.6);
                emit.(time,pitch,g[\amp]*shape,pan,g[\hold],g[\name],i);
            };
        };
        ["LB_HARP_SWEEP_PLAN",gestures.size,gestures.collect { |g| g[\pitches].size }.sum].postln;
    };
    mapping.do { |m| rows.add([base.endTime-0.3,[\b_free,m[\buffer]]]) };
};
base.score=rows.asArray;base.sort;base.write(output,TempoClock.new(1));
["LB_HARP_EXPORTED",variant,solo,base.endTime,harps.size,mapping.size,rows.size].postln;
0.exit;
)
