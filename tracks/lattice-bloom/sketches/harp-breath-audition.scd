// Eight-bar wood-to-breath experiment. Same46notes and7gestures in both variants.
// control = accepted gesture/source, candidate = transformed decay + bloom afterimage.
// LB_HARP_SCORE_OSC required; LB_HARP_VARIANT=control|candidate, LB_HARP_SOLO=0|1.
(
var directory=thisProcess.nowExecutingPath.dirname,track=directory.dirname;
var output="LB_HARP_SCORE_OSC".getenv,variant="LB_HARP_VARIANT".getenv ? "candidate";
var solo="LB_HARP_SOLO".getenv=="1",candidate,base,rows=List.new,harps=List.new;
var mapping=List.new,definitions,master,serial=12000,beat=60/72,leadIn=0.35;
var startBar=72,barCount=12,harpStartBar=72,harpBus=32,group=1000;
var gestures,emit,imageMappings;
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
definitions=[
    SynthDef(\lbHarpBreathPluck,{ |out=32,buf=100,midi=72,rootHz=523.2511,amp=0.08,
        pan=0,span=3,cutoff=4800,amount=0,bowBuf=3,cycleA=1,cycleB=2|
        var ratio=midi.midicps/rootHz,speed=BufRateScale.kr(buf)*ratio;
        var raw=PlayBuf.ar(2,buf,speed,doneAction:2);
        // A short safety fade keeps the recorded attack; long natural decays overlap.
        var release=(BufDur.kr(buf)/ratio-span-0.003).max(0.7);
        var env=EnvGen.ar(Env.linen(0.003,span.max(0.05),release,1,-3),doneAction:2);
        var sound=LPF.ar(HPF.ar(LeakDC.ar(raw),85),cutoff);
        var direct=Balance2.ar(sound[0],sound[1],pan);
        var wood=PlayBuf.ar(1,bowBuf,BufRateScale.kr(bowBuf)*(midi.midicps/130.808230907031),loop:1);
        var freq=midi.midicps;
        var phase=Phasor.ar(0,freq*BufFrames.kr(cycleA)/SampleRate.ir,0,BufFrames.kr(cycleA));
        var uw=BufRd.ar(1,cycleA,phase,1,4);
        var aa=BufRd.ar(1,cycleB,(phase+(BufFrames.kr(cycleB)*0.17)).wrap(0,BufFrames.kr(cycleB)),1,4);
        var vowel=LPF.ar(HPF.ar((uw*0.93)+(aa*0.07),100),2300)*0.9;
        var wooden=LPF.ar(HPF.ar(LeakDC.ar(wood),100),1850)*2.5;
        var material=EnvGen.kr(Env([0,0.12,0.72,0.90],[0.25,0.65,1.70],[0,1,0]));
        // Follow harp energy; the vowel never becomes a separately held pad.
        var follower=Amplitude.kr(sound[0],0.020,0.25);
        var target=((wooden*(1-material))+(vowel*material))*follower*3.2;
        var transport=FluidAudioTransport.ar(sound[0],target,material,1024,64,2048,2048);
        // No delayed dry signal: every attack stays in exactly its original place.
        var change=EnvGen.kr(Env([0,0,0.68,0.78],[0.12,0.90,1.80],[0,1,0]))*amount;
        var resonance=Pan2.ar(LPF.ar(HPF.ar(LeakDC.ar(transport),100),3500),pan*0.85);
        Out.ar(out,((direct*(1-change))+(resonance*change))*amp*3*env);
    }),
    SynthDef(\lbHarpBloomAfterimage,{ |out=32,buf=200,midi=72,rootHz=523.2511,
        amp=0.055,pan=0,voice=0|
        var position=0.09+SinOsc.kr(0.035,voice*1.7).range(-0.006,0.006);
        var grains=GrainBuf.ar(2,Impulse.ar(11,voice*0.19),0.48,buf,midi.midicps/rootHz,
            position,4,pan+SinOsc.kr(0.03,voice).range(-0.06,0.06),-1,32);
        var env=EnvGen.kr(Env.linen(0.65,1.1,2.5,1,-4),doneAction:2);
        var sound=LPF.ar(LPF.ar(HPF.ar(LeakDC.ar(grains),200),2200),2200);
        Out.ar(out,sound*env*amp*3);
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
        rows.add([time,[\s_new,\lbHarpBreathPluck,serial,0,group,\out,harpBus,
            \buf,sample[\buffer],\rootHz,sample[\hz],\midi,pitch,\amp,amplitude,
            \pan,pan,\span,span,\cutoff,4800,\amount,if(candidate,1,0)]]);
        ["LB_HARP_GESTURE_NOTE",gesture,index,time,pitch,amplitude,sample[\pitch]].postln;
    };
    {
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
    }.value;
    if(candidate) {
        imageMappings=[72,79,82].collect { |pitch,index|
            var sample=mapping.minItem { |m| (m[\pitch]-pitch).abs };
            var buffer=200+index,time=leadIn+(16*beat)+(17.1*beat)+1.25;
            var pan=[-0.43,0.12,0.49][index];
            // GrainBuf reads a mono source. Keep the original first channel,
            // avoiding cancellation from the stereo harp's opposing mic phases.
            rows.add([0.01,[\b_allocReadChannel,buffer,sample[\path],0,-1,0]]);
            rows.add([time,[\s_new,\lbHarpBloomAfterimage,12500+index,0,group,
                \out,harpBus,\buf,buffer,\rootHz,sample[\hz],\midi,pitch,
                \amp,0.055,\pan,pan,\voice,index]]);
            rows.add([base.endTime-0.3,[\b_free,buffer]]);
            ["LB_HARP_AFTERIMAGE",time,pitch,sample[\pitch],buffer,4.25].postln;
            buffer
        };
    };
    mapping.do { |m| rows.add([base.endTime-0.3,[\b_free,m[\buffer]]]) };
};
base.score=rows.asArray;base.sort;base.write(output,TempoClock.new(1));
["LB_HARP_EXPORTED",variant,solo,base.endTime,serial-12000,mapping.size,rows.size].postln;
0.exit;
)
