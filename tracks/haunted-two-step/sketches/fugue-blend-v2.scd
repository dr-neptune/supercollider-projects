// Effects-first audition of the exact accepted recorded fugue, bars5–12.
// HTS_BLEND_OSC, HTS_BLEND_SOURCE: prepared6ch source with four-bar preroll.
(
var output="HTS_BLEND_OSC".getenv,source="HTS_BLEND_SOURCE".getenv;
var seconds=("HTS_BLEND_SECONDS".getenv ? "29.368181818182").asFloat;
var setup=0.1,finish=setup+seconds+0.04,rows=List.new,definition,score;
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_BLEND_OSC and HTS_BLEND_SOURCE").throw};
if(File.exists(source).not) {Error("Missing prepared accepted fugue").throw};
definition=SynthDef(\htsFugueBlendV2,{ |buf=0,out=0,hold=29.37|
    var original,drums,music,body,chorus,early,feed,taps,room,activity,duck;
    var wet,candidate,fade;
    original=PlayBuf.ar(6,buf,BufRateScale.kr(buf));
    drums=[original[2],original[3]];
    music=[original[4],original[5]];
    // Modest soft body around the retained guide; no new pitched oscillator.
    body=LPF.ar(LeakDC.ar((music*1.65).tanh/1.65),3200);
    body=BPeakEQ.ar(body,1050,0.75,-1.8);
    chorus=DelayC.ar(body.reverse,0.04,
        [0.013,0.019]+(SinOsc.kr([0.21,0.17],[0.4,2.1])*[0.0010,0.0013]));
    chorus=LPF.ar(HPF.ar(chorus,170),3000)*0.16;
    early=AllpassC.ar(body,0.04,[0.0071,0.0113],0.07);
    early=AllpassC.ar(early,0.04,[0.0179,0.0137],0.09);
    early=LPF.ar(HPF.ar(early,220),3400)*0.09;

    // Shared dark dotted-eighth / quarter echoes and a room for all3 voices.
    feed=LPF.ar(HPF.ar(body,220),3200);
    taps=CombC.ar(feed.reverse,0.7,[60/132*0.75,60/132],1.15);
    taps=LPF.ar(HPF.ar(taps,330),2600)*0.18;
    room=JPverb.ar(DelayC.ar(feed,0.1,0.024),3.0,0.74,1.4,
        earlyDiff:0.77,modDepth:0.12,modFreq:0.18,low:0.12,high:0.30);
    room=LPF.ar(HPF.ar(room,270),3600)*0.42;
    activity=Amplitude.kr((body[0].abs+body[1].abs)*0.5,0.008,0.18);
    duck=(0.08/(activity+0.08)).clip(0.48,1);
    wet=LeakDC.ar(chorus+early+((taps+room)*duck));
    candidate=drums+body+wet;
    fade=EnvGen.kr(Env([1,1,0,0],[(hold-1.2).max(0.1),0.65,0.55],[0,-4,0]));
    Out.ar(out,candidate*fade);
    Out.ar(out+2,[original[0],original[1]]*fade);
    Out.ar(out+4,drums*fade);
    Out.ar(out+6,body*fade);
    Out.ar(out+8,wet*fade);
});
rows.add([0,[\d_recv,definition.asBytes]]);
rows.add([0,[\b_allocRead,0,source]]);
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsFugueBlendV2,2000,0,1000,\hold,seconds]]);
rows.add([setup+seconds+0.01,[\n_free,1000]]);
rows.add([setup+seconds+0.02,[\b_free,0]]);
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(output,TempoClock.new(1));
["HTS_FUGUE_BLEND_V2_EXPORTED","setup",setup,"sourceSeconds",seconds,
    "roomT60",3.0,"predelay",0.024,"delayBeats",[0.75,1.0],"finish",finish].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
