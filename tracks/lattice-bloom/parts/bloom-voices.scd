// The accepted glass -> vowel voice is reused without changing its core.
(
var directory=thisProcess.nowExecutingPath.dirname;
(directory+/+"../sketches/warm-corridor-glass-voices.scd").load;
(directory+/+"calm-bowed-pad.scd").load;
~lbBloomDefinitions=~lbCorridorDefinitions.select { |d| d.name==\lbCorridorGlass }++[
    SynthDef(\lbBloomVowel,{ |out=16,cycleA=1,cycleB=2,midi=60,amp=0.036,
        attack=2.5,hold=10,release=5.5,phaseAt=0,pan=0,voice=0,hp=110,cutoff=2250,detune=0.0012|
        var freq=midi.midicps,total=attack+hold+release;
        var phase=Phasor.ar(0,freq*[1-detune,1+detune]*BufFrames.kr(cycleA)/SampleRate.ir,
            0,BufFrames.kr(cycleA));
        var phase2=(phase+(BufFrames.kr(cycleB)*0.17)).wrap(0,BufFrames.kr(cycleB));
        var soft=BufRd.ar(1,cycleA,phase,1,4),open=BufRd.ar(1,cycleB,phase2,1,4);
        var morph=SinOsc.kr(0.013,(voice*0.7)+(phaseAt*0.013*2pi)).range(0.06,0.15);
        var breath=SinOsc.kr(0.031,(voice*0.9)+(phaseAt*0.031*2pi)).range(0.88,1);
        var tone=LPF.ar(HPF.ar((soft*(1-morph))+(open*morph),hp),cutoff);
        var time=Line.kr(phaseAt,total,(total-phaseAt).max(0.01),doneAction:2);
        var env=IEnvGen.kr(Env([0,1,1,0],[attack,hold.max(0.02),release],[2,0,-4]),time);
        Out.ar(out,Balance2.ar(tone[0],tone[1],pan)*env*breath*amp);
    }),
    // A real bowed double-bass body, pitched from the measured C3 fundamental.
    SynthDef(\lbBloomRootlet,{ |out=22,buf=3,midi=60,amp=0.065,pan=0,
        attack=0.035,hold=0.45,release=1.8,cutoff=1700|
        var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*(midi.midicps/130.808145),loop:1);
        var env=EnvGen.ar(Env([0,1,0.70,0],[attack,hold,release],[2,-2,-5]),doneAction:2);
        var tone=LPF.ar(HPF.ar(LeakDC.ar(raw),100),cutoff);
        var body=AllpassC.ar(tone,0.04,0.017,0.10)*0.13;
        Out.ar(out,Pan2.ar(tone+body,pan)*env*amp);
    }),
    SynthDef(\lbBloomWater,{ |out=24,buf=4,amp=0.045,pan=0,rate=0.86|
        var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate);
        var env=EnvGen.ar(Env.linen(0.025,0.72,0.45,1,-4),doneAction:2);
        var sound=LPF.ar(HPF.ar(raw,450),4200);
        var halo=AllpassC.ar(Pan2.ar(sound,pan.neg),0.14,[0.037,0.061],0.25)*0.25;
        Out.ar(out,(Pan2.ar(sound,pan)+halo)*env*amp);
    }),
    SynthDef(\lbBloomSpace,{ |out=0,pad=16,floor=18,lead=20,support=22,texture=24,
        dryOut=26,wetOut=28,bowed=30,bowLevel=0,gate=1,body=346.6667,width=1.45,air=1,gain=1.72,padLevel=1,phaseAt=0|
        var open=Line.kr((phaseAt/26.666667).clip(0,1),1,(26.666667-phaseAt).max(0.001));
        var p=In.ar(lead,2),v=(In.ar(pad,2)+(In.ar(bowed,2)*Lag.kr(bowLevel,6)))*Lag.kr(padLevel,3.8);
        var ground=In.ar(floor,2);
        var roots=In.ar(support,2),water=In.ar(texture,2),source=p+v;
        var feed=LPF.ar(HPF.ar(source+(roots*0.62)+(water*0.75),200),3500);
        var early=AllpassC.ar(DelayC.ar(feed,0.3,[0.081,0.137]),0.3,[0.127,0.173],2.4);
        var echoes=CombC.ar(feed.reverse,2.5,[1.17,1.83],8.2);
        var far=JPverb.ar(early+(echoes*0.17),8.5,0.64,3.0,
            earlyDiff:0.78,modDepth:0.06,modFreq:0.11,
            low:0.48,mid:1,high:0.28,lowcut:380,highcut:2900);
        var wet=LPF.ar(HPF.ar((early*0.13)+(echoes*0.13)+(far*0.72),170),4300);
        var mid=(wet[0]+wet[1])*0.5,side=(wet[0]-wet[1])*0.5;
        var spread=(0.70+(open*0.75))*Lag.kr(width/1.45,3.8);
        var spacious=[mid+(side*spread),mid-(side*spread)]*Lag.kr(air,4);
        var dry=(source*0.78)+(ground*0.95)+(roots*0.82)+(water*0.70);
        var env=EnvGen.kr(Env.asr(0.8,1,4,-4),gate);
        var mix=LPF.ar(LeakDC.ar(dry+spacious),6500);
        mix=(mix*1.22).tanh/1.22;
        Out.ar(out,Limiter.ar(mix*gain,0.86,0.01)*env);
        // Diagnostics use owned private buses during two-channel playback.
        Out.ar(dryOut,dry*env);Out.ar(wetOut,spacious*env);
    })
]++[~lbBloomBowedDefinition];
)
