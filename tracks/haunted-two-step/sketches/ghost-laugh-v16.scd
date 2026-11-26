// Each inflection is an exhaled, lightly voiced syllable.
// Two short gestures use different vowels, breath timing and stereo positions.
(
var rows=List.new, defs, score, file="HTS_LAUGH_BED".getenv;
var seconds="HTS_LAUGH_SECONDS".getenv.asFloat, setup=0.1;
try {
    defs=[
        SynthDef(\htsLaughBed,{ OffsetOut.ar(0,PlayBuf.ar(2,0,BufRateScale.kr(0))) }),
        SynthDef(\htsLaughBreath,{ |freq=310, length=0.14, open=1, amp=1, pan=(-0.25), seed=51|
            var t, jaw, pitch, breath, closure, glottis, source, mouth, air, voice, dry, reflection;
            RandSeed.ir(1,seed);
            t=Line.ar(0,1,length).clip(0,1);
            jaw=sin(t*pi).squared;
            pitch=freq*(1+(0.11*jaw)-(0.18*t)+LFNoise2.kr(38,0.012));
            breath=PinkNoise.ar;
            closure=EnvGen.ar(Env([0,1,0.85,0],[0.15,0.25,0.60]*length,[1,0,-3]));
            glottis=LPF.ar(VarSaw.ar(pitch,0.2,0.12+(jaw*0.14)),4800);
            source=(glottis*EnvGen.ar(Env([0,0,1,0],[0.14,0.20,0.66]*length,[0,1,-2]))*0.60)
                 +(breath*closure*(1.15-(0.28*jaw)));
            mouth=BPF.ar(source,540+(jaw*300*open),0.19)*1.4
                 +BPF.ar(source,1860-(jaw*380*open),0.16)*1.55
                 +BPF.ar(source,2840+(jaw*170),0.15)*0.72;
            air=BPF.ar(breath,3900,0.64)*closure*0.18;
            voice=HPF.ar(mouth+air,230)*amp;
            dry=Pan2.ar(voice,pan);
            reflection=DelayC.ar(dry.reverse,0.1,[0.048,0.075])*0.22
                +DelayC.ar(dry.reverse,0.4,0.341)*0.10;
            OffsetOut.ar(2,dry+reflection);
            Line.kr(0,1,length+0.40,doneAction:2);
        })
    ];
    defs.do {|def| rows.add([0,[\d_recv,def.asBytes]]) };
    rows.add([0,[\b_allocRead,0,file]]);
    rows.add([0.02,[\g_new,1000,0,0]]);
    rows.add([setup,[\s_new,\htsLaughBed,1001,0,1000]]);
    [
        [3.740,330,0.133,0.83,0.78,-0.34],
        [3.886,301,0.153,1.05,1.0,-0.27],
        [4.074,274,0.105,0.78,0.53,-0.22],
        [11.000,285,0.157,0.72,1.0,0.41],
        [11.193,255,0.116,0.68,0.64,0.34]
    ].do {|p,i|
        rows.add([setup+p[0],[\s_new,\htsLaughBreath,2000+i,1,1000,\freq,p[1],
            \length,p[2],\open,p[3],\amp,p[4],\pan,p[5],\seed,261+i]])
    };
    rows.add([setup+seconds+0.02,[\n_free,1000]]);
    rows.add([setup+seconds+0.03,[\b_free,0]]);
    rows.add([setup+seconds+0.05,[0]]);
    score=Score.new; score.score=rows.asArray; score.sort;
    score.write("HTS_LAUGH_OSC".getenv,TempoClock.new(1)); 0.exit;
} {|error| error.reportError; 1.exit};
)
