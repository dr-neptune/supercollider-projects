// FluCoMa 1.0.10 AudioTransport: original impacts, transported ringing bodies.
(
~ttaTransportDefinition=SynthDef(\ttaGlassStreet, { |out=0,buf=0,streetBuf=5,
    freq=330,rootHz=2008.30078125,hold=0.16,amp=0.23,pan=0,
    interpolation=0.4,streetPosition=0,streetGain=3,anchor=0.30|
    var latency=1024*SampleDur.ir;
    var shape=EnvGen.ar(Env([0,1,0.78,0],[0.001,hold,0.60],[-1,-3,-5]));
    var glass=HPF.ar(PlayBuf.ar(1,buf,BufRateScale.kr(buf)*(freq/rootHz)),85)*shape;
    var street=PlayBuf.ar(1,streetBuf,BufRateScale.kr(streetBuf),1,
        streetPosition*BufSampleRate.kr(streetBuf),loop:1);
    var target=LPF.ar(HPF.ar(street,110),6500)*shape*streetGain;
    var transported=FluidAudioTransport.ar(glass,target,interpolation,1024,64,2048,2048);
    var dry=DelayN.ar(glass,0.05,latency);
    // Protect the first 25ms; introduce the new body during the next 45ms.
    var body=EnvGen.ar(Env([0,0,1],[latency+0.025,0.045]));
    var life=EnvGen.kr(Env([1,1,0],[hold+0.601+latency,0.025]),doneAction:2);
    var signal=(dry*(1-(body*(1-anchor))))+(transported*body*(1-anchor));
    Out.ar(out,Pan2.ar(LeakDC.ar(signal)*amp*life,pan));
});
)
