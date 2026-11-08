// KOL-42. Piano uses an existing Salamander recording. Vowel body derives
// from Between Two Steps' btsBreathingChord, with a quieter closed-vowel mix.
(
~lbCorridorDefinitions=[
    SynthDef(\lbCorridorPiano, { |out=20,buf=0,midi=72,amp=0.16,pan=0,cutoff=2600|
        var rate=(midi-74).midiratio;
        var raw=PlayBuf.ar(2,buf,BufRateScale.kr(buf)*rate,1,0,0);
        var duration=BufDur.kr(buf)/rate;
        var env=EnvGen.ar(Env.linen(0.009,(duration-0.059).max(0.01),0.05),doneAction:2);
        raw=LPF.ar(HPF.ar(LeakDC.ar(raw),150),cutoff);
        Out.ar(out,Balance2.ar(raw[0],raw[1],pan)*env*amp);
    }),
    SynthDef(\lbCorridorVowel, { |out=16,cycleA=1,cycleB=2,midi=60,amp=0.036,
        attack=2.5,hold=10,release=5.5,pan=0,voice=0,hp=110,cutoff=2250,detune=0.0012|
        var freq=midi.midicps;
        var phase=Phasor.ar(0,freq*[1-detune,1+detune]*BufFrames.kr(cycleA)/SampleRate.ir,
            0,BufFrames.kr(cycleA));
        var phase2=(phase+(BufFrames.kr(cycleB)*0.17)).wrap(0,BufFrames.kr(cycleB));
        var soft=BufRd.ar(1,cycleA,phase,1,4),open=BufRd.ar(1,cycleB,phase2,1,4);
        var morph=SinOsc.kr(0.013,voice*0.7).range(0.06,0.15);
        var breath=SinOsc.kr(0.031,voice*0.9).range(0.88,1);
        var tone=LPF.ar(HPF.ar((soft*(1-morph))+(open*morph),hp),cutoff);
        var env=EnvGen.kr(Env([0,1,1,0],[attack,hold.max(0.02),release],[2,0,-4]),doneAction:2);
        Out.ar(out,Balance2.ar(tone[0],tone[1],pan)*env*breath*amp);
    }),
    SynthDef(\lbCorridorSpace, { |pad=16,floor=18,piano=20,gate=1,body=26.6667|
        var open=Line.kr(0,1,body),p=In.ar(piano,2),v=In.ar(pad,2),ground=In.ar(floor,2);
        var source=p+v;
        var feed=LPF.ar(HPF.ar(source,200),3500);
        var early=AllpassC.ar(DelayC.ar(feed,0.3,[0.081,0.137]),0.3,[0.127,0.173],2.4);
        var echoes=CombC.ar(feed.reverse,2.5,[1.17,1.83],8.2);
        var far=JPverb.ar(early+(echoes*0.17),8.5,0.64,3.0,
            earlyDiff:0.78,modDepth:0.06,modFreq:0.11,
            low:0.48,mid:1,high:0.28,lowcut:380,highcut:2900);
        var wet=LPF.ar(HPF.ar((early*0.13)+(echoes*0.13)+(far*0.72),170),4300);
        var mid=(wet[0]+wet[1])*0.5,side=(wet[0]-wet[1])*0.5;
        var width=0.70+(open*0.75);
        var spacious=[mid+(side*width),mid-(side*width)];
        var dry=(source*0.78)+(ground*0.95);
        var env=EnvGen.kr(Env.asr(0.8,1,4,-4),gate);
        var mix=LPF.ar(LeakDC.ar(dry+spacious),6500);
        mix=(mix*1.22).tanh/1.22;
        Out.ar(0,Limiter.ar(mix,0.86,0.01)*env);
        // Diagnostic dry / room stems; delivered preview uses channels 0/1.
        Out.ar(2,dry*env);Out.ar(4,spacious*env);
    })
];
)
