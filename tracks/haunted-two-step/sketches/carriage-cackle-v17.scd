// Original short vowel loops, with five syllables from the V16 performance.
(
var scorePath="HTS_CACKLE_OSC".getenv, cuePath="HTS_CACKLE_CUES".getenv;
var events=List.new, cues=thisProcess.interpreter.executeFile(cuePath);
var vowel, voice, score;
try {
    // Sample a voiced harmonic shape into a 32-position, 16-level cycle.
    vowel={|weights|
        var cycle=Array.fill(32,{|i|
            weights.collect({|weight,h| weight*sin(2pi*(i/32)*(h+1)+(h*0.19))}).sum
        }).normalize(-1,1).collect({|x| ((x+1)*7.5).round/7.5-1 });
        LocalBuf.newFrom(cycle++[cycle.first])
    };
    voice=SynthDef(\htsCarriageCackle,{|freq=310,length=0.14,open=1,amp=1,pan=0,seed=51|
        var ee,ah,t,step,phase,jaw,pitched,hiss,breath,env,dry,reflection;
        RandSeed.ir(1,seed);
        ee=vowel.([0.43,0.75,0.21,0.13,0.19,0.48,0.65,0.24,0.13]);
        ah=vowel.([0.28,0.92,0.87,0.19,0.62,0.34,0.15,0.09,0.17]);
        t=Line.ar(0,1,length);
        // A little catch up in pitch, then three unequal descending steps.
        step=((t>0.12)*3)-((t>0.36)*2)-((t>0.59)*3)-((t>0.78)*3);
        phase=Phasor.ar(0,(freq*Lag.ar(step,0.0018).midiratio)*32*SampleDur.ir,0,32);
        jaw=EnvGen.ar(Env([0,0,1,0.74,0.32],[0.13,0.08,0.48,0.31]*length));
        pitched=XFade2.ar(IndexL.ar(ee,phase),IndexL.ar(ah,phase),(jaw*open*2-1).clip(-1,1));
        hiss=BPF.ar(WhiteNoise.ar,3150,0.52);
        breath=EnvGen.ar(Env.perc(0.003,0.030,1,-4))*hiss*0.38;
        env=EnvGen.ar(Env([0,0.84,1,0.50,0],[0.06,0.22,0.41,0.31]*length,[1,1,-1,-3]));
        dry=Pan2.ar(HPF.ar(LPF.ar(pitched*env+breath,5100),255)*amp,pan);
        reflection=DelayC.ar(dry.reverse,0.1,[0.048,0.075])*0.22
                  +DelayC.ar(dry.reverse,0.4,0.341)*0.10;
        OffsetOut.ar(0,dry+reflection);
        Line.kr(0,1,length+0.40,doneAction:2);
    });
    events.add([0,[\d_recv,voice.asBytes]]);
    events.add([0.02,[\g_new,1000,0,0]]);
    cues.do {|c,i| events.add([c[0],[\s_new,voice.name,2000+i,1,1000,
        \freq,c[1],\length,c[2],\open,c[3],\amp,c[4],\pan,c[5],\seed,c[6]]])};
    events.add([0.12+"HTS_CACKLE_SECONDS".getenv.asFloat,[\n_free,1000]]);
    events.add([0.15+"HTS_CACKLE_SECONDS".getenv.asFloat,[0]]);
    score=Score.new; score.score=events.asArray; score.sort;
    score.write(scorePath,TempoClock.new(1)); 0.exit;
} {|error| error.reportError; 1.exit};
)
