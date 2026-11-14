// Musical support stays inside the approved recorded-glass palette.
(
~ttaHingeResonanceDef=SynthDef(\ttaHingeResonance, { |out=0,buf=0,freq=165,
    rootHz=2008.30078125,hold=3.5,attack=0.18,release=0.8,
    amp=0.055,pan=0,cutoff=1900|
    var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*(freq/rootHz));
    var envelope=EnvGen.kr(Env.linen(attack,hold,release,-3),doneAction:2);
    var body=LPF.ar(HPF.ar(LeakDC.ar(raw),35),cutoff);
    Out.ar(out,Pan2.ar(body*envelope*amp,pan));
});
~ttaHingeBedDef=SynthDef(\ttaHingeBed, { |out=0,buf=6,amp=0.45|
    var raw=PlayBuf.ar(2,buf,BufRateScale.kr(buf),doneAction:2);
    Out.ar(out,raw*amp);
});
~ttaHingeRoomDef=SynthDef(\ttaHingeRoom, { |in=16,harmIn=18,bedIn=20,
    foreground=1,harmony=1,amp=1.2,audible=1,gate=1|
    var lead=In.ar(in,2)*Lag.kr(foreground,0.035);
    var harmonic=In.ar(harmIn,2)*Lag.kr(harmony,0.08);
    var bed=In.ar(bedIn,2);
    var dry=lead+harmonic+bed;
    var echo=LPF.ar(CombC.ar(lead.reverse,0.7,(60/116)*0.75,0.95),3800)*0.055;
    var room=JPverb.ar(HPF.ar(dry,160),1.4,0.65,0.9,
        modDepth:0.05,modFreq:0.17,low:0.25,high:0.55);
    var gap=EnvGen.kr(Env.asr(0.012,1,0.035,-4),audible);
    var end=EnvGen.kr(Env.asr(0.005,1,2.5,-5),gate,doneAction:2);
    Out.ar(0,LeakDC.ar(dry+echo+(room*0.13))*amp*gap*end);
});
)
