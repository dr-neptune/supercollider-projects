// KOL-38. Discrete Brownian approximation: independent zero-mean Gaussian
// increments per beat, reflected at [-1,1]. Seeded in a separate Routine.
// Kick attack/body, timing, pitch and amplitude remain constant.
(
var directory=thisProcess.nowExecutingPath.dirname;
var hits=List.new,states=List.new,walk;
(directory +/+ "open-room-drum-plan.scd").load;

walk=Routine({
    var noiseState=(-0.30),widthState=0.0;
    thisThread.randSeed=271828;
    33.do { |i|
        if(i>0) {
            noiseState=(noiseState+0.0.gauss(0.26)).fold(-1.0,1.0);
            widthState=(widthState+0.0.gauss(0.20)).fold(-1.0,1.0);
        };
        [noiseState,widthState].yield;
    };
});
33.do { |i|
    var state=walk.next;
    var noise=state[0].linlin(-1,1,0.012,0.075);
    var width=state[1].linlin(-1,1,0.16,0.48);
    var seed=64001+i;
    states.add([i,state[0],state[1],noise,width,seed]);
    // Same sampled kick as the strong KOL-37 downbeat, now every quarter.
    hits.add([i*4,0,0.68,0.36,0.94,0,28,0.13,2.7,noise,width,seed]);
};

8.do { |bar|
    var at=bar*16;
    // Room accents support the pulse; no displaced tom/rim/snare fills.
    hits.add([at+8,1,0.22,0.68,0.79,if(bar.even,-0.13,0.14),145,1.35,4.8]);
    hits.add([at+8.13,6,0.09,0.46,0.91,if(bar.even,0.13,-0.14),640,1.35,3.8]);
    [2,10].do { |step,i|
        hits.add([at+step,4,0.05,0.45,0.71,if(i==0,-0.48,0.48),2200,0.85,2.5]);
    };
};

SynthDef(\lbBrownianKick, { |out=0,room=0,buf=0,amp=0.68,rate=0.94,
    hold=0.36,pan=0,highpass=28,send=0.13,drive=2.7,
    noiseAmt=0.034,pulseWidth=0.32,seed=64001|
    var raw,env,body,crushed,shaped,grainEnv,pulseEnv,grain,pulse,stereo;
    RandSeed.ir(1,seed);
    raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate,1,0,0);
    env=EnvGen.ar(Env.linen(0.0005,(hold-0.0205).max(0.005),0.020),doneAction:2);
    body=HPF.ar(LeakDC.ar(raw),highpass);
    crushed=(body*drive).tanh/drive.sqrt;
    shaped=LPF.ar((body*0.24)+(crushed*0.76),10500);
    grainEnv=EnvGen.ar(Env.perc(0.0015,0.11,1,-5));
    pulseEnv=EnvGen.ar(Env.perc(0.0015,0.17,1,-6));
    grain=BPF.ar(WhiteNoise.ar,1800,0.8)*noiseAmt*grainEnv;
    // Filtered pulse adds a changing low-mid edge, leaving the sampled
    // sub/attack intact. Only its duty cycle changes; pitch stays 54 Hz.
    pulse=HPF.ar(LPF.ar(Pulse.ar(54,pulseWidth),1100),125)*0.085*pulseEnv;
    stereo=Pan2.ar((shaped*env)+grain+pulse,pan)*amp;
    Out.ar(out,stereo);
    Out.ar(room,stereo*send);
}).asSynthDesc;

~lbDrums=~lbDrums.copy.putAll((
    hits:hits,kickSynth:\lbBrownianKick,
    synthNames:~lbDrums.synthNames++[\lbBrownianKick],
    brownianStates:states,seed:271828
));
states.do { |state| (["LB_BROWNIAN_STATE"]++state).postln };
)
