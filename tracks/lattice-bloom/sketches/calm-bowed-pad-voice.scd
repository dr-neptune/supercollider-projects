// KOL-46 revision: warm middle body, subdued upper colour, steady long grains.
(
~lbBowedPadDefinition=SynthDef(\lbCalmBowedPad,{ |out=16,buf=3,midi=60,amp=0.108,
    pan=0,attack=3.8,hold=10,release=3.5,phaseAt=0,activity=0,amount=1,seed=131107,voice=0|
    var random=RandSeed.ir(1,seed),freq=midi.midicps,ratio=freq/130.808230907031;
    var growth=Lag.kr(activity.clip(0,35)/35,6);
    var position=(0.34+(growth*0.04)+LFNoise2.kr(0.013).range(-0.006,0.006)).clip(0.25,0.45);
    var grains=GrainBuf.ar(2,Impulse.ar(14+(voice*0.07),voice*0.13),0.95,buf,ratio,
        position,4,pan*0.4+LFNoise2.kr(0.02).range(-0.10,0.10),-1,32);
    var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*ratio,loop:1);
    var cutoff=750+(growth*150);
    var center=Pan2.ar(LPF.ar(LPF.ar(HPF.ar(LeakDC.ar(raw),110),cutoff),cutoff),pan*0.5);
    var surface=LPF.ar(LPF.ar(HPF.ar(LeakDC.ar(grains),140),cutoff+100),cutoff+100);
    var total=attack+hold+release;
    var time=Line.kr(phaseAt,total,(total-phaseAt).max(0.01),doneAction:2);
    var envelope=IEnvGen.kr(Env([0,1,1,0],[attack,hold.max(0.02),release],[2,0,-4]),time);
    var entry=Line.kr(0,1,1.4);
    // Activity now changes surface/colour gently; the body stays settled.
    Out.ar(out,((center*0.65)+(surface*0.25))*envelope*entry*amp*amount*(0.68+(growth*0.08)));
});
)
