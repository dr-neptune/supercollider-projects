// Additive dub character over the exact positively received V3 performance.
// HTS_FX_OSC=/absolute/score.osc HTS_FX_SOURCE=/absolute/v3-six-channel.wav
// HTS_FX_CUES=/absolute/throw-cues.scd HTS_FX_TRACE=/absolute/controls.tsv
// Six output channels: candidate, untouched V3, new effect return.
(
var output="HTS_FX_OSC".getenv, source="HTS_FX_SOURCE".getenv;
var cuePath="HTS_FX_CUES".getenv, trace="HTS_FX_TRACE".getenv;
var duration=22.096, setup=0.1, finish=setup+duration+0.04;
var rows=List.new, cues, definition, score;
try {
if(output.isNil or: {source.isNil or: {cuePath.isNil}}) {
    Error("Set HTS_FX_OSC, HTS_FX_SOURCE and HTS_FX_CUES").throw;
};
if(File.exists(source).not or: {File.exists(cuePath).not}) {
    Error("Missing frozen V3 input or derived throw cues").throw;
};
cues=thisProcess.interpreter.executeFile(cuePath);
definition=SynthDef(\htsDubCharacterV4,{ |buf=0,out=0,seconds=22.096,
    drumSend=0,musicSend=0,warp=0.12,level=1.8|
    var original,dry,drums,music,local,feedD,feedM,primaryIn,secondaryIn;
    var primary,secondary,a,b,room,wet,duck,activity,drift,ratio,fade;
    RandSeed.ir(1,64192);
    original=PlayBuf.ar(6,buf,BufRateScale.kr(buf));
    dry=[original[0],original[1]];
    drums=[original[2],original[3]];
    music=[original[4],original[5]];
    feedD=LPF.ar(HPF.ar(drums,550),4200)*Lag.kr(drumSend,0.008);
    feedM=LPF.ar(HPF.ar(music,430),3200)*Lag.kr(musicSend,0.018);
    local=LocalIn.ar(4);
    drift=SinOsc.kr([0.31,0.27],[0.4,2.1]).range(-0.0013,0.0013)
        +(LFNoise1.kr([0.6,0.53])*0.0008);
    primaryIn=feedD+(local.copyRange(0,1)*(0.56+(Lag.kr(warp,0.3)*0.10)))
        +(local.copyRange(2,3).reverse*0.08);
    primary=DelayC.ar(primaryIn,1,[0.340909,0.227273]+drift);
    a=LPF.ar(HPF.ar(LeakDC.ar((primary*2.4).tanh/2.4),330),3100);

    // A lower, unstable afterimage opens around two phrase endings.
    ratio=(-12+(Lag.kr(warp,0.55)*0.55)).midiratio;
    secondaryIn=(feedM*0.70)+(feedD*0.12)
        +(local.copyRange(0,1).reverse*0.18)+(local.copyRange(2,3)*0.38);
    secondary=PitchShift.ar(secondaryIn,0.11,ratio,0.006,0.018);
    secondary=DelayC.ar(secondary,1,[0.227273,0.681818]+drift);
    b=LPF.ar(HPF.ar(LeakDC.ar((secondary*2.1).tanh/2.1),260),2400);
    room=JPverb.ar((a*0.20)+(b*0.65),3.1,0.73,1.8,
        modDepth:0.13,modFreq:0.17,low:0.16,high:0.30);
    room=LPF.ar(HPF.ar(room,380),3000);
    activity=Amplitude.kr(drums.sum.abs*0.5,0.003,0.10);
    duck=(0.05/(activity+0.04)).clip(0.5,1);
    fade=EnvGen.kr(Env([1,1,0,0],[seconds-1.2,0.65,0.55],[0,-4,0]));
    LocalOut.ar((a++b)*fade);
    wet=LeakDC.ar((a*0.95)+(b*0.65)+(room*0.32))*duck*level*fade;
    Out.ar(out,dry+wet);
    Out.ar(out+2,dry);
    Out.ar(out+4,wet);
});
rows.add([0,[\d_recv,definition.asBytes]]);
rows.add([0,[\b_allocRead,0,source]]);
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsDubCharacterV4,2000,0,1000,\seconds,duration]]);
cues.do { |cue|
    if(cue[0]<0 or: {cue[0]>=(duration-1.2)}) {Error("Effect cue outside phrase/release").throw};
    rows.add([setup+cue[0],[\n_set,2000]++cue.copyToEnd(1)]);
};
rows.add([setup+duration+0.01,[\n_free,1000]]);
rows.add([setup+duration+0.02,[\b_free,0]]);
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(output,TempoClock.new(1));
if(trace.notNil) {
    File.use(trace,"w",{ |file|
        file.write("seconds_from_source_start\tcontrols\n");
        cues.do { |cue| file.write(cue.asString++"\n") };
    });
};
["HTS_DUB_V4_EXPORTED","cues",cues.size,"setup",setup,
    "duration",duration,"finish",finish,"seed",64192].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
