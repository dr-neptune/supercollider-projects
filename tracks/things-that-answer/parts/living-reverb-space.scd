// Same accepted return, with optional slow tone/width motion in its wet branch.
(
var tone=Env([4800,5800,3900,5200,4800],[2.6,2.9,2.3,2.2],\sine);
var spread=Env([0,0.13,-0.08,0.06,0],[3.4,2.8,2.5,1.5],\sine);
~ttaAliveToneEnvelope=tone;~ttaAliveWidthEnvelope=spread;
~ttaAliveBloomDefinition={ |enabled=1|
    SynthDef(\ttaPeakBloom,{ |in=16,out=0,amount=0,width=1.25,gate=1|
        var motion=NamedControl.kr(\motion,enabled);
        var cutoff=4800+((EnvGen.kr(tone)-4800)*motion);
        var spreadWidth=width+(EnvGen.kr(spread)*motion);
        var source=LPF.ar(HPF.ar(In.ar(in,2),220),cutoff);
        var delayed=DelayN.ar(source,0.08,0.035);
        var room=JPverb.ar(delayed,1.8,0.70,1.05,
            modDepth:0.04,modFreq:0.15,low:0.15,high:0.45);
        var middle=(room[0]+room[1])*0.5;
        var side=(room[0]-room[1])*0.5*spreadWidth;
        var life=EnvGen.kr(Env.asr(0.02,1,1.4,-5),gate,doneAction:2);
        Out.ar(out,LeakDC.ar([middle+side,middle-side])*Lag.kr(amount,0.09)*life);
    });
};
~ttaAliveDefinitions=(still:~ttaAliveBloomDefinition.(0),moving:~ttaAliveBloomDefinition.(1));
)
