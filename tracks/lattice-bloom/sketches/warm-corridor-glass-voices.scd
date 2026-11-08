// KOL-43. Keep the accepted vowel/floor/space definitions byte-identical.
// The foreground now transports a real glass resonance toward a vowel body.
(
var directory=thisProcess.nowExecutingPath.dirname,foreground;
(directory +/+ "warm-corridor-voices.scd").load;
foreground=SynthDef(\lbCorridorGlass, { |out=20,buf=0,midi=72,amp=0.16,
    pan=0,cutoff=2600,cycleA=1,cycleB=2,anchor=0.30|
    var freq=midi.midicps,latency=1024*SampleDur.ir;
    var shape=EnvGen.ar(Env([0,1,0.76,0],[0.012,0.65,2.1],[-2,-1,-5]));
    var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*(freq/2008.30078125),1,0,0);
    var glass=LPF.ar(HPF.ar(LeakDC.ar(raw),130),cutoff)*shape;
    var phase=Phasor.ar(0,freq*BufFrames.kr(cycleA)/SampleRate.ir,0,BufFrames.kr(cycleA));
    var soft=BufRd.ar(1,cycleA,phase,1,4);
    var open=BufRd.ar(1,cycleB,(phase+(BufFrames.kr(cycleB)*0.17)).wrap(0,BufFrames.kr(cycleB)),1,4);
    var breathEnv=EnvGen.ar(Env([0,1,0.68,0],[0.16,0.60,1.90],[2,-1,-5]));
    var target=LPF.ar(HPF.ar((soft*0.91)+(open*0.09),130),cutoff.min(2400))*breathEnv*0.22;
    var morph=EnvGen.kr(Env([0.05,0.12,0.60,0.74],[0.035,0.55,1.1],[0,-1,1]));
    var transported=FluidAudioTransport.ar(glass,target,morph,1024,64,2048,2048);
    var dry=DelayN.ar(glass,0.05,latency);
    // Preserve a tangible onset, then let the ringing material become breath.
    var body=EnvGen.ar(Env([0,0,1],[latency+0.025,0.080]));
    var life=EnvGen.kr(Env([1,1,0],[3.3+latency,0.18]),doneAction:2);
    var signal=LeakDC.ar((dry*(1-(body*(1-anchor))))+(transported*body*(1-anchor)));
    var center=Pan2.ar(signal,pan);
    var halo=AllpassC.ar(Pan2.ar(signal,pan.neg),0.04,[0.0071,0.0137],0.14)*0.12;
    Out.ar(out,(center+halo)*amp*life);
});
~lbCorridorDefinitions=~lbCorridorDefinitions.reject { |def| def.name==\lbCorridorPiano }++[foreground];
)
