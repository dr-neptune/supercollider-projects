// KOL-46: an added surface inside the accepted choir, never a new note lane.
(
~lbBowedPadDefinition=SynthDef(\lbBowedPad,{ |out=16,buf=3,midi=60,amp=0.108,
    pan=0,attack=3.8,hold=10,release=3.5,phaseAt=0,activity=0,amount=1,seed=131107,voice=0|
    var random=RandSeed.ir(1,seed),freq=midi.midicps,ratio=freq/130.808230907031;
    var growth=Lag.kr(activity.clip(0,35)/35,2.5);
    var position=(0.16+(growth*0.52)+LFNoise2.kr(0.031).range(-0.065,0.065)).clip(0.06,0.88);
    var grains=GrainBuf.ar(2,Impulse.ar(9.1+(voice*0.113),voice*0.13),
        0.52+(growth*0.12),buf,ratio*LFNoise1.kr(0.13).range(0.9994,1.0006),
        position,4,LFNoise2.kr(0.19).range(-0.55,0.55),-1,32);
    var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*ratio,loop:1);
    var cutoff=1500+(growth*700);
    var center=Pan2.ar(LPF.ar(HPF.ar(LeakDC.ar(raw),110),cutoff),pan*0.65);
    var surface=LPF.ar(HPF.ar(LeakDC.ar(grains),140),cutoff+150);
    var total=attack+hold+release;
    var time=Line.kr(phaseAt,total,(total-phaseAt).max(0.01),doneAction:2);
    var envelope=IEnvGen.kr(Env([0,1,1,0],[attack,hold.max(0.02),release],[2,0,-4]),time);
    var entry=Line.kr(0,1,0.8);
    // A quiet present body and a broader, continuously changing grain surface.
    Out.ar(out,((center*0.45)+(surface*0.60))*envelope*entry*amp*amount*(0.18+(growth*0.82)));
});
)
