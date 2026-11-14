// Native sample voices: retain the glass impact and its inharmonic body.
(
~ttaGlassDef = SynthDef(\ttaGlass, { |out=0,buf=0,freq=330,rootHz=2009,
    hold=0.16,amp=0.23,pan=0|
    var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*(freq/rootHz));
    var env=EnvGen.kr(Env([0,1,0.78,0],[0.001,hold,0.60],[-1,-3,-5]),doneAction:2);
    Out.ar(out,Pan2.ar(LeakDC.ar(HPF.ar(raw,85))*env*amp,pan));
});
~ttaObjectDef = SynthDef(\ttaObject, { |out=0,buf=0,position=0,rate=1,
    hold=0.32,attack=0.003,release=0.06,amp=0.12,pan=0,hp=80,lp=9500|
    var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate,1,position*BufSampleRate.kr(buf));
    var env=EnvGen.kr(Env.linen(attack,(hold-attack-release).max(0.01),release),doneAction:2);
    var tone=LPF.ar(HPF.ar(LeakDC.ar(raw),hp),lp);
    Out.ar(out,Pan2.ar(tone*env*amp,pan));
});
~ttaRoomDef = SynthDef(\ttaRoom, { |in=16,out=0,amp=1.35,gate=1|
    var dry=In.ar(in,2);
    var room=JPverb.ar(HPF.ar(dry,180),1.3,0.65,0.8,
        modDepth:0.05,modFreq:0.17,low:0.3,high:0.55);
    var fade=EnvGen.kr(Env.asr(0.005,1,2.5,-5),gate,doneAction:2);
    Out.ar(out,LeakDC.ar(dry+(room*0.13))*amp*fade);
});
)
