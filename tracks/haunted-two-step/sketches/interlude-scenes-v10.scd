// Native interlude-only alternative on exact accepted V9 source recording.
// HTS_INTERLUDE_OSC/DIR/CUES/SECONDS. Sources: master/reverse/slosh/grain/tape/latch.
(
var output="HTS_INTERLUDE_OSC".getenv,dir="HTS_INTERLUDE_DIR".getenv;
var cues="HTS_INTERLUDE_CUES".getenv,seconds=("HTS_INTERLUDE_SECONDS".getenv ? "185.1354583333333").asFloat;
var rows=List.new,defs,score,scenes,setup=0.1,finish=setup+seconds+0.04;
try {
if(output.isNil or: {dir.isNil or: {cues.isNil}}) {Error("Use render-interludes-v10.py").throw};
scenes=thisProcess.interpreter.executeFile(cues);
defs=[
    SynthDef(\htsInterludeBedV10,{ |buf=0,out=0,duck=1|
        var x=PlayBuf.ar(2,buf,BufRateScale.kr(buf));
        Out.ar(out,x);Out.ar(out+8,x*Lag.kr(duck,0.02));
    }),
    SynthDef(\htsReversePostcardV10,{ |out=2,hold=3.6363636|
        var x,shape,body,room,life;
        RandSeed.ir(1,10101);
        x=PlayBuf.ar(2,1,BufRateScale.kr(1)*(-2),1,BufFrames.kr(1)-1);
        shape=EnvGen.ar(Env([0,0.25,1,0],[hold*0.60,hold*0.32,hold*0.08],[2,1,-4]));
        body=DelayC.ar(x,0.03,0.009+SinOsc.kr([0.31,0.27],[0,1.7])*0.0012);
        body=LPF.ar(HPF.ar((body*2.1).tanh/2.1,230),XLine.kr(1200,3700,hold))*shape;
        room=JPverb.ar(body.reverse,1.8,0.72,0.85,modDepth:0.11,modFreq:0.17);
        life=EnvGen.kr(Env([1,1,0,0],[hold+2,0.5,0.1],[0,-4,0]),doneAction:2);
        OffsetOut.ar(out,LeakDC.ar(body+(LPF.ar(HPF.ar(room,300),3200)*0.34))*life);
    }),
    SynthDef(\htsPocketFairgroundV10,{ |out=4,hold=3.6363636|
        var scrape,excite,bells,trig,rate,centre,grains,clicks,body,room,shape,life;
        RandID.ir(1);RandSeed.ir(1,10102);
        scrape=PlayBuf.ar(2,2,BufRateScale.kr(2)*0.5);
        excite=HPF.ar((scrape[0].abs+scrape[1].abs)*0.5,30)*0.035;
        bells=Splay.ar(Ringz.ar(excite,[54,57,61,64].midicps,[0.25,0.4,0.6,0.9],
            [0.8,0.55,0.4,0.3]),0.7,0.7);
        trig=Impulse.kr(5.2)+Dust.kr(1.3);
        rate=Demand.kr(trig,0,Dseq([0.5,1,2,1],inf));
        centre=Demand.kr(trig,0,Dseq([0.7,2.2,4.1,5.7,6.4,3.2],inf));
        grains=TGrains.ar(2,trig,3,rate,centre,0.19,
            Demand.kr(trig,0,Dseq([-0.6,0.5,-0.2,0.7],inf)),0.24,4);
        clicks=Pan2.ar(PlayBuf.ar(1,5,BufRateScale.kr(5)*0.83,Dust.kr(1.6)),
            SinOsc.kr(0.37)*0.45)*0.11;
        shape=EnvGen.ar(Env.linen(0.04,hold-0.18,0.14));
        body=LPF.ar((bells*2.5)+(grains*0.7)+clicks+(scrape*0.035),4100)*shape;
        room=FreeVerb2.ar(body[0],body[1],1,0.47,0.72);
        life=EnvGen.kr(Env([1,1,0,0],[hold+2,0.5,0.1],[0,-4,0]),doneAction:2);
        OffsetOut.ar(out,LeakDC.ar(body+(room*0.22))*life);
    }),
    SynthDef(\htsTapeTrapdoorV10,{ |out=6,hold=3.6363636|
        var x,halo,shape,body,room,life,rate;
        RandSeed.ir(1,10103);
        rate=XLine.kr(1,0.23,hold*0.85);
        x=PlayBuf.ar(2,4,BufRateScale.kr(4)*rate);
        halo=PlayBuf.ar(2,1,BufRateScale.kr(1)*(-2),1,BufFrames.kr(1)-1);
        shape=EnvGen.ar(Env([0,1,0.8,0],[0.035,hold-0.535,0.5],[1,-1,-4]));
        body=LPF.ar(HPF.ar((x*2.8).tanh/2.8,90),XLine.kr(5000,530,hold))*shape;
        body=body+LPF.ar(HPF.ar(halo,550),2500)*shape*0.12
            +(LPF.ar(BrownNoise.ar(0.004),1300)*shape);
        room=JPverb.ar(body.reverse,2.2,0.8,1.1,modDepth:0.13,modFreq:0.19);
        life=EnvGen.kr(Env([1,1,0,0],[hold+2,0.5,0.1],[0,-4,0]),doneAction:2);
        OffsetOut.ar(out,LeakDC.ar(body+(LPF.ar(HPF.ar(room,280),2600)*0.30))*life);
    })
];
defs.do { |d| rows.add([0,[\d_recv,d.asBytes]]) };
["master","reverse","slosh","grain","tape","latch"].do { |name,i|
    rows.add([0,[\b_allocRead,i,dir+/+(name++".wav")]])
};
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsInterludeBedV10,2000,0,1000]]);
scenes.do { |s,i|
    rows.add([setup+s[0],[\n_set,2000,\duck,s[3]]]);
    rows.add([setup+s[0],[\s_new,s[2],2100+i,1,1000,\hold,s[1]]]);
    rows.add([setup+s[0]+s[1],[\n_set,2000,\duck,1]]);
};
rows.add([setup+seconds+0.01,[\n_free,1000]]);
6.do { |i| rows.add([setup+seconds+0.02,[\b_free,i]]) };
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
["HTS_INTERLUDES_V10_EXPORTED","scenes",scenes.size,"setup",setup,"seconds",seconds,"finish",finish].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
