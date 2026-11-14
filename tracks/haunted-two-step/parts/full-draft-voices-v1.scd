// Full-draft native voices; retained sources plus explicit arrangement processors.
(
~htsFullDefinitions=[
SynthDef(\htsHitV1,{ |out=16,send=20,buf=0,amp=0.3,hold=0.1,pan=0,rate=1,wet=0.03|
        var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate);
        var envelope=EnvGen.ar(Env.linen(0.0005,(hold-0.0075).max(0.002),0.007),doneAction:2);
        var sound=Pan2.ar(LeakDC.ar(raw)*envelope*amp,pan);
        Out.ar(out,sound); Out.ar(send,HPF.ar(sound,600)*wet);
    }),
    SynthDef(\htsBassV1,{ |out=18,freq=46.25,hold=0.4,amp=0.2,accent=0.5|
        var envelope=EnvGen.ar(Env([0,1,0.83,0],[0.009,hold,0.10],[-2,0,-5]),doneAction:2);
        var core=SinOsc.ar(freq)+SinOsc.ar(freq*2,0,0.19);
        var skin=LPF.ar(VarSaw.ar(freq*0.999,0,0.46),
            EnvGen.kr(Env([650,220],[0.19])))*0.13;
        Out.ar(out,Pan2.ar(LeakDC.ar((core+skin).tanh)*envelope*amp));
    }),
    SynthDef(\htsChordV1,{ |out=18,send=22,freq=220,hold=3.1,amp=0.05,pan=0,seed=40|
        var phase,uw,aa,body,envelope,motion;
        RandSeed.ir(1,seed);
        phase=Phasor.ar(0,freq*[0.9975,1.0025]*BufFrames.kr(10)/SampleRate.ir,
            0,BufFrames.kr(10));
        uw=BufRd.ar(1,10,phase,1,4);
        aa=BufRd.ar(1,11,(phase+(BufFrames.kr(11)*0.13)).wrap(0,BufFrames.kr(11)),1,4);
        motion=SinOsc.kr(0.12,seed*0.3).range(0.09,0.24);
        body=LPF.ar(HPF.ar((uw*(1-motion))+(aa*motion),190),
            SinOsc.kr(0.08,seed).range(1700,2600));
        envelope=EnvGen.ar(Env([0,1,0.8,0],[0.28,hold,1.8],[2,-1,-4]),doneAction:2);
        body=Balance2.ar(body[0],body[1],pan)*envelope*amp;
        Out.ar(out,body); Out.ar(send,body*0.75);
    }),
    SynthDef(\htsVoiceV1,{ |out=18,send=22,freq=440,hold=0.24,amp=0.065,pan=0,seed=519|
        var phase,raw,breath,formant,env,sound;
        RandSeed.ir(1,seed);
        phase=Phasor.ar(0,freq*[0.999,1.001]*BufFrames.kr(11)/SampleRate.ir,0,BufFrames.kr(11));
        raw=BufRd.ar(1,11,phase,1,4);
        breath=BPF.ar(PinkNoise.ar(0.08),1800,0.4);
        formant=LPF.ar(HPF.ar(raw,320),3600);
        env=EnvGen.ar(Env([0,1,0.68,0],[0.023,hold,0.36],[1,-2,-5]),doneAction:2);
        sound=Balance2.ar(formant[0]+breath,formant[1]+breath,pan)*env*amp;
        Out.ar(out,sound); Out.ar(send,sound*0.9);
    }),
    SynthDef(\htsSurfaceV1,{ |out=18,hold=14.5|
        var env,texture;
        RandSeed.ir(1,81623);
        texture=LPF.ar(HPF.ar(PinkNoise.ar(0.0009),500),4800);
        texture=texture+(LPF.ar(Dust2.ar(15)*0.003,2300));
        env=EnvGen.kr(Env([0,1,1,0],[0.25,hold,0.8]),doneAction:2);
        Out.ar(out,Pan2.ar(texture*env));
    }),
    SynthDef(\htsDrumSpaceV1,{ |in=16,send=20,out=24|
        var dry=In.ar(in,2),feed=In.ar(send,2),echo,room;
        echo=CombC.ar(feed.reverse,0.6,[0.17045,0.28409],0.6);
        room=FreeVerb2.ar(feed[0],feed[1],0.65,0.56,0.65);
        dry=BHiShelf.ar((dry*1.35).tanh/1.35,6400,0.7,-2);
        Out.ar(out,LeakDC.ar(dry+(LPF.ar(echo,6200)*0.27)+(room*0.18)));
    }),
    SynthDef(\htsToneSpaceV1,{ |in=18,send=22,out=26|
        var dry=In.ar(in,2),feed=In.ar(send,2),echo,room;
        echo=CombC.ar(feed.reverse,0.8,[0.34091,0.56818],2.2);
        room=JPverb.ar(DelayC.ar(feed,0.1,0.027),4.2,0.67,1.7,
            modDepth:0.13,modFreq:0.19,low:0.15,high:0.33);
        Out.ar(out,dry+(LPF.ar(HPF.ar(echo,450),3700)*0.18)
            +(LPF.ar(HPF.ar(room,300),4200)*0.42));
    }),
SynthDef(\htsKickFilthV5,{ |out=16,buf=1,amp=0.6,rate=0.98,tail=0.52,seed=71001,level=0.55|
        var raw,excite,modes,noise,noiseEnv,body,filter,arrival,envelope;
        RandSeed.ir(1,seed);
        raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate)*amp;
        // Reuse this recorded kick to excite its dirty, longer upper body.
        excite=raw*EnvGen.ar(Env.perc(0.0005,0.028,1,-5));
        modes=Mix(Ringz.ar(excite*0.09,[108,161,283]*rate,
            [1.20,0.80,0.50],[1,0.30,0.15]));
        noiseEnv=EnvGen.ar(Env.perc(0.002,0.15,1,-4));
        noise=BPF.ar(PinkNoise.ar(0.18)*amp,
            XLine.kr(1700,280,0.14),0.8)*noiseEnv;
        body=((HPF.ar(raw,75)*4.5)+(modes*2.6)+(noise*3.4)).tanh/3.2;
        filter=XLine.kr(1350,330,0.29);
        body=LPF.ar(HPF.ar(body,62),filter);
        // Keep the original onset; the extra rasp/body arrives 8 ms later.
        arrival=EnvGen.ar(Env([0,0,1],[0.008,0.004],[0,1]));
        envelope=EnvGen.ar(Env([1,1,0],[0.08,(tail-0.08).max(0.05)],[0,-1.8]),doneAction:2);
        Out.ar(out,Pan2.ar(LeakDC.ar(body)*arrival*envelope*level));
    }),

    SynthDef(\htsFullGrooveV1,{ |out=16,buf=12,amp=1,position=0.35,hold=14.545,cutoff=14000|
        var raw=PlayBuf.ar(2,buf,BufRateScale.kr(buf),1,position*BufSampleRate.kr(buf));
        var env=EnvGen.ar(Env.linen(0.001,(hold-0.001).max(0.01),0.10),doneAction:2);
        Out.ar(out,LPF.ar(raw,cutoff)*env*amp);
    }),
    SynthDef(\htsFullDrumMixV1,{ |in=16,warpIn=28,out=30,mainGate=1|
        var main=In.ar(in,2)*Lag.kr(mainGate,0.003);
        var odd=In.ar(warpIn,2);
        odd=LPF.ar(BHiShelf.ar(BPeakEQ.ar(odd,310,0.85,3.5),2600,0.7,-5.5),3850);
        odd=LeakDC.ar((odd*2.3).tanh/1.8);
        Out.ar(out,main+odd);
    }),
    SynthDef(\htsFullMusicWearV1,{ |in=26,out=32,warp=0,openness=0|
        var dry=In.ar(in,2)*1.25,w=Lag.kr(warp,0.035),open=Lag.kr(openness,0.3);
        var wow=SinOsc.kr(0.28,0.4)*0.0007,flutter=SinOsc.kr(5.7,1.1)*0.000035;
        var shifted,mid,side,ratio;
        dry=DelayC.ar(dry,0.02,0.0035+wow+flutter);
        dry=LPF.ar(((dry*3.2+0.045).tanh-0.045.tanh)/2.6,1900+(open*950));
        dry=BPeakEQ.ar(dry,460,0.8,1.7);
        ratio=(SinOsc.kr(0.17).range(-0.25,0.18)*w).midiratio;
        shifted=PitchShift.ar(dry,0.09,ratio,0.002*w,0.01*w);
        dry=XFade2.ar(dry,shifted,(w*2)-1);
        mid=(dry[0]+dry[1])*0.5;
        side=(dry[0]-dry[1])*0.5*(0.6+(open*0.35)-(w*0.40));
        Out.ar(out,[mid+side,mid-side]*1.244);
    }),
    SynthDef(\htsFullDubV1,{ |drumsIn=30,musicIn=32,out=34,drumSend=0,musicSend=0,warp=0.12,level=1.8|
        var drums=In.ar(drumsIn,2),music=In.ar(musicIn,2),feedD,feedM,local,drift;
        var primaryIn,secondaryIn,a,b,room,activity,duck,ratio;
        RandSeed.ir(1,64192);
        feedD=LPF.ar(HPF.ar(drums,550),4200)*Lag.kr(drumSend,0.008);
        feedM=LPF.ar(HPF.ar(music,430),3200)*Lag.kr(musicSend,0.018);
        local=LocalIn.ar(4);
        drift=SinOsc.kr([0.31,0.27],[0.4,2.1]).range(-0.0013,0.0013);
        primaryIn=feedD+(local.copyRange(0,1)*(0.56+(Lag.kr(warp,0.3)*0.10)))
            +(local.copyRange(2,3).reverse*0.08);
        a=DelayC.ar(primaryIn,1,[0.340909,0.227273]+drift);
        a=LPF.ar(HPF.ar(LeakDC.ar((a*2.4).tanh/2.4),330),3100);
        ratio=(-12+(Lag.kr(warp,0.55)*0.55)).midiratio;
        secondaryIn=(feedM*0.70)+(feedD*0.12)
            +(local.copyRange(0,1).reverse*0.18)+(local.copyRange(2,3)*0.38);
        b=PitchShift.ar(secondaryIn,0.11,ratio,0.006,0.018);
        b=DelayC.ar(b,1,[0.227273,0.681818]+drift);
        b=LPF.ar(HPF.ar(LeakDC.ar((b*2.1).tanh/2.1),260),2400);
        room=JPverb.ar((a*0.20)+(b*0.65),3.1,0.73,1.8,
            modDepth:0.13,modFreq:0.17,low:0.16,high:0.30);
        room=LPF.ar(HPF.ar(room,380),3000);
        activity=Amplitude.kr(drums.sum.abs*0.5,0.003,0.10);
        duck=(0.05/(activity+0.04)).clip(0.5,1);
        LocalOut.ar(a++b);
        Out.ar(out,LeakDC.ar((a*0.95)+(b*0.65)+(room*0.32))*duck*Lag.kr(level,0.025));
    }),
    SynthDef(\htsFullPrintV1,{ |drums=30,music=32,fx=34,out=0,duration=240|
        var d=In.ar(drums,2),m=In.ar(music,2),f=In.ar(fx,2),fade;
        fade=EnvGen.kr(Env([1,1,0,0],[(duration-1.2).max(0.1),0.65,0.55],[0,-4,0]));
        Out.ar(out,LeakDC.ar(d+m+f)*fade);
        Out.ar(out+2,LeakDC.ar(d)*fade);
    })

];
)

