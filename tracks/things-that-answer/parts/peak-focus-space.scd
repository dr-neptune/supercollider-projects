// A quiet extra return for the peak only; dry attacks and original room survive.
(
~ttaPeakBloomDef=SynthDef(\ttaPeakBloom,{ |in=16,out=0,amount=0,width=1.25,gate=1|
    var source=LPF.ar(HPF.ar(In.ar(in,2),220),4800);
    var delayed=DelayN.ar(source,0.08,0.035);
    var room=JPverb.ar(delayed,1.8,0.70,1.05,
        modDepth:0.04,modFreq:0.15,low:0.15,high:0.45);
    var middle=(room[0]+room[1])*0.5;
    var side=(room[0]-room[1])*0.5*width;
    var life=EnvGen.kr(Env.asr(0.02,1,1.4,-5),gate,doneAction:2);
    Out.ar(out,LeakDC.ar([middle+side,middle-side])*Lag.kr(amount,0.09)*life);
});
)
