// Six audio-rate FM operators. Modulation enters frequency, not phase.
// 0: two parallel 3-operator stacks. 1: one 6-operator cascade.
// 2: braided stacks with quiet, bounded one-control-block feedback.
// The outer attack/release follows the accepted AM note's articulation.
(
~lbFM6Definition=SynthDef(\lbSixFM, { |out=0,freq=220,hold=0.5,velocity=0.7,
    color=0,algorithm=0,index=0.9,pan=0|
    var mode=algorithm.round.clip(0,2);
    var decay=(hold*0.5).min(0.30);
    var env=EnvGen.kr(Env([0,1,0.64,0.64,0],
        [0.008,decay,(hold-decay-0.008).max(0.01),0.72],[-3,-3,0,-4]),doneAction:2);
    var movement=EnvGen.kr(Env([1.9,0.70,0.32],[0.10,hold+0.35],[-4,-3]));
    var amount=index.clip(0.2,1.8)*movement*(1-(color.clip(0,1)*0.15));
    var feedback=LPF.ar(LeakDC.ar(LocalIn.ar(2)),6500).tanh;
    var fb=Select.kr(mode,[0.0,0.025,0.13]);
    var op6,op5,op4,op3,op2,op1,carrier,signal;
    op6=SinOsc.ar((freq*Select.kr(mode,[3.001,0.5,2.997]))
        +(feedback[0]*freq*fb));
    op5=SinOsc.ar((freq*Select.kr(mode,[1.5,2,1.001]))
        +(op6*freq*amount*0.48));
    op4=SinOsc.ar((freq*Select.kr(mode,[1.003,2.5,0.501]))
        +(op5*freq*amount*0.60)+(feedback[1]*freq*fb));
    op3=SinOsc.ar((freq*Select.kr(mode,[2,3,4.001]))
        +(op4*freq*amount*Select.kr(mode,[0,0.42,0.22])));
    op2=SinOsc.ar((freq*Select.kr(mode,[1,2,1.5]))
        +(op3*freq*amount*0.62)+(op5*freq*amount*Select.kr(mode,[0,0,0.16])));
    op1=SinOsc.ar(freq+(op2*freq*amount*0.76)
        +(op4*freq*amount*Select.kr(mode,[0,0,0.14])));
    LocalOut.ar([op1,op4]*0.75);
    carrier=SelectX.ar(mode,[(op1*0.72)+(op4*0.28),op1,
        (op1*0.78)+(op4*0.22)]);
    signal=LPF.ar(LeakDC.ar(carrier),(freq*12+1200).clip(1200,9500));
    signal=(signal*1.35).tanh/1.35;
    Out.ar(out,Pan2.ar(signal*env*velocity.clip(0,1).pow(1.3)*0.43,pan));
});
)
