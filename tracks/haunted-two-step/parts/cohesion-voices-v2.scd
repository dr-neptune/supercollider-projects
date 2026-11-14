// Short listening alternative; reuse full-draft voices and recorded waveforms.
(
~htsCohesionDefinitions=[
    SynthDef(\htsArpV2,{ |out=18,send=20,freq=440,hold=0.18,amp=0.09,pan= -0.1,seed=519|
        var phase,raw,breath,formant,env,sound;
        RandSeed.ir(1,seed);
        phase=Phasor.ar(0,freq*[0.999,1.001]*BufFrames.kr(11)/SampleRate.ir,0,BufFrames.kr(11));
        raw=BufRd.ar(1,11,phase,1,4);
        breath=BPF.ar(PinkNoise.ar(0.08),1800,0.4);
        formant=LPF.ar(HPF.ar(raw,320),3600);
        // Same 23 ms attack; shorter, less sustained phrase body and release.
        env=EnvGen.ar(Env([0,1,0.28,0],[0.023,hold,0.12],[1,-3,-5]),doneAction:2);
        sound=Balance2.ar(formant[0]+breath,formant[1]+breath,pan)*env*amp;
        Out.ar(out,sound);Out.ar(send,sound*0.24);
    }),
    SynthDef(\htsPadV2,{ |out=18,send=20,freq=220,hold=2.9,amp=0.042,pan=0,seed=40|
        var phase,uw,aa,body,envelope,motion;
        RandSeed.ir(1,seed);
        phase=Phasor.ar(0,freq*[0.9975,1.0025]*BufFrames.kr(10)/SampleRate.ir,0,BufFrames.kr(10));
        uw=BufRd.ar(1,10,phase,1,4);
        aa=BufRd.ar(1,11,(phase+(BufFrames.kr(11)*0.13)).wrap(0,BufFrames.kr(11)),1,4);
        motion=SinOsc.kr(0.12,seed*0.3).range(0.09,0.24);
        body=LPF.ar(HPF.ar((uw*(1-motion))+(aa*motion),190),SinOsc.kr(0.08,seed).range(1700,2600));
        envelope=EnvGen.ar(Env([0,1,0.8,0],[0.28,hold,0.38],[2,-1,-4]),doneAction:2);
        body=Balance2.ar(body[0],body[1],pan)*envelope*amp;
        Out.ar(out,body);Out.ar(send,body*0.20);
    }),
    SynthDef(\htsToneSpaceV2,{ |in=18,send=20,out=26|
        var dry=In.ar(in,2),feed=In.ar(send,2),echo,room;
        // A single dotted-eighth reflection; avoid recirculating old harmony.
        echo=DelayC.ar(feed.reverse,0.8,[0.340909,0.340909]);
        room=JPverb.ar(DelayC.ar(feed,0.1,0.027),1.25,0.67,1.7,
            modDepth:0.13,modFreq:0.19,low:0.15,high:0.33);
        Out.ar(out,dry+(LPF.ar(HPF.ar(echo,450),3700)*0.18)
            +(LPF.ar(HPF.ar(room,300),4200)*0.18));
    }),
    SynthDef(\htsCohesionPrintV2,{ |out=0,duration=22.096|
        var d=In.ar(30,2),m=In.ar(32,2),f=In.ar(34,2),fade;
        fade=EnvGen.kr(Env([1,1,0,0],[(duration-1.2).max(0.1),0.65,0.55],[0,-4,0]));
        Out.ar(out,LeakDC.ar(d+m+f)*fade);
        Out.ar(out+2,LeakDC.ar(d)*fade);
        Out.ar(out+4,LeakDC.ar(m+f)*fade);
    })
];
)
