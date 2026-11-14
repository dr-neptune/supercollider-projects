// Native ghost-space audition. Source6ch: V7 reference/drums/fugue pairs.
// Adapted from HTS dub V4 and BTS Rainbow-space; not a hardware pedal model.
(
var output="HTS_GHOST_OSC".getenv,source="HTS_GHOST_SOURCE".getenv;
var seconds=("HTS_GHOST_SECONDS".getenv ? "25.1354583333333").asFloat;
var rows=List.new,definition,score,setup=0.1,finish=setup+seconds+0.04;
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_GHOST_OSC and HTS_GHOST_SOURCE").throw};
definition=SynthDef(\htsFugueGhostV8,{ |buf=0,out=0,sourceSeconds=25.1354583333333,drumRoomSend=0.04|
    var x,reference,drums,music,feed,feedD,local,magic,feedback,pitch,ratio,tracking;
    var primaryIn,secondaryIn,primary,secondary,a,b,echo,room,rainbow,activity,duck,fade;
    RandID.ir(1);RandSeed.ir(1,64192);
    x=PlayBuf.ar(6,buf,BufRateScale.kr(buf));
    reference=[x[0],x[1]];drums=[x[2],x[3]];music=[x[4],x[5]];
    feed=LPF.ar(HPF.ar(music,220),3200);
    feedD=LPF.ar(HPF.ar(drums,550),4200);
    magic=EnvGen.kr(Env([0.14,0.14,0.34,0.14,0.14,0.40,0.14,0.14],
        [5.9,0.8,0.8,5.7,0.9,0.9,10.1354583333333],\sine));
    feedback=0.55+(magic*0.32);
    pitch=0.04+(magic*0.14)+SinOsc.kr(0.11).range(-0.025,0.025);
    ratio=pitch.midiratio;
    tracking=(SinOsc.kr([0.073,0.091],[0,1.7]).range(0.104,0.1933333)
        +(magic*0.0733333))*(120/132);
    local=LocalIn.ar(4);
    primaryIn=(feed*0.42)+(local.copyRange(0,1)*feedback)
        +(local.copyRange(2,3).reverse*(0.08+(magic*0.12)));
    secondaryIn=(feed.reverse*0.12)+(local.copyRange(0,1).reverse*0.45)
        +(local.copyRange(2,3)*feedback*0.48);
    primary=DelayC.ar(PitchShift.ar(primaryIn,0.085,ratio,0.007,0.014),0.65,tracking);
    secondary=DelayC.ar(PitchShift.ar(secondaryIn,0.12,ratio*2,0.004,0.02),0.7,
        ([0.375,0.625]+SinOsc.kr([0.13,0.17]).range(-0.004,0.004))*(120/132));
    a=LPF.ar(HPF.ar(LeakDC.ar((primary*2).tanh/2),240),3100);
    b=LPF.ar(HPF.ar(LeakDC.ar((secondary*2.4).tanh/2.4),330),3000);
    echo=LPF.ar(HPF.ar(CombC.ar(feed.reverse,0.7,[60/132*0.75,60/132*1.25],1.4),320),3100);
    room=JPverb.ar(DelayC.ar((feed*0.35)+(feedD*drumRoomSend)+(a*0.20)+(b*0.35),0.1,0.024),
        3.1,0.73,1.8,modDepth:0.13,modFreq:0.17,low:0.16,high:0.30);
    room=LPF.ar(HPF.ar(room,380),3000);
    activity=Amplitude.kr(drums[0].abs.max(drums[1].abs),0.003,0.12);
    duck=(0.055/(activity+0.04)).clip(0.55,1);
    fade=EnvGen.kr(Env([0,1,1,0,0],[0.025,sourceSeconds-0.825,0.6,0.2],[0,0,-4,0]));
    LocalOut.ar((a++b)*fade);
    rainbow=LeakDC.ar((a*0.95)+(b*0.35)+(echo*0.15))*duck*fade;
    room=LeakDC.ar(room)*duck*fade;
    Out.ar(out,reference);
    Out.ar(out+2,drums);
    Out.ar(out+4,music);
    Out.ar(out+6,room);
    Out.ar(out+8,rainbow);
});
rows.add([0,[\d_recv,definition.asBytes]]);
rows.add([0,[\b_allocRead,0,source]]);
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsFugueGhostV8,2000,0,1000,\sourceSeconds,seconds,\drumRoomSend,0.04]]);
rows.add([setup+seconds+0.01,[\n_free,1000]]);
rows.add([setup+seconds+0.02,[\b_free,0]]);
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
["HTS_FUGUE_GHOST_V8_EXPORTED","setup",setup,"sourceSeconds",seconds,
    "roomT60",3.1,"drumRoomSend",0.04,"seed",64192,"finish",finish].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
