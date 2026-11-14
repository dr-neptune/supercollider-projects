// V3 listening spike: same eight bars/samples; role-specific drum timing and dynamics.
// Render its drums, then combine with the frozen original music before unchanged V2 wear.
// Offline: HTS_SCORE_OSC=/absolute/unique/score.osc ./bin/sclang -D <this file>
// A six-channel render contains mix L/R, drums L/R, and music L/R at matching gain.
(
var directory=thisProcess.nowExecutingPath.dirname, track=directory.dirname;
var output="HTS_SCORE_OSC".getenv, trace="HTS_EVENT_TSV".getenv;
var bpm=132, beat=60/bpm, lead=0.35, bars=8, tail=7.2;
var musicEnd=lead+(bars*4*beat), finish=musicEnd+tail;
var rows=List.new, events=List.new, serial=3000, group=1000;
var drums=16, tones=18, drumSend=20, toneSend=22, drumMix=24, toneMix=26;
var add, note, hit, swung, definitions, score, paths;
var hitCounts=IdentityDictionary.new;
var roots=[30,26,33,28]; // F# minor -> D -> A -> E, two bars per field.
var voicings=[[57,61,64,68],[57,61,64,66],[56,59,61,64],[56,61,66,68]];
try {
if(output.isNil) {Error("HTS_SCORE_OSC required; this is an offline listening sketch").throw};
paths=["private-tanzbar/kick.wav","prepared-v1/snare-air.wav",
    "prepared-v1/snare-ghost.wav","private-tanzbar/hat-tight.wav",
    "private-tanzbar/hat-open.wav","private-tanzbar/rim.wav",
    "private-tanzbar/clap.wav","prepared-v1/break-tick.wav",
    "prepared-v1/keys.wav","prepared-v1/latch.wav",
    "voice/vowel-uw.wav","voice/vowel-aa.wav"].collect { |name| track+/+"samples"+/+name };
paths.do { |path| if(File.exists(path).not) {Error("Missing sample: "++path).throw} };
add={ |time,msg| rows.add([time,msg]) };
note={ |position,name,args,role|
    var time=lead+(position*beat);
    if(position<0 or: {position>=32}) {Error("Musical event outside eight bars").throw};
    serial=serial+1;
    add.(time,[\s_new,name,serial,0,group]++args);
    events.add([time,position,name,role,args]);
};
// Pairwise 62% sixteenth swing; the second sixteenth is 27.27 ms late.
swung={ |position| position+if(((position*4).round.asInteger%2)==1,0.06,0) };
// Recurring pushes/drags and accents: repeatable phrasing, not uniform random jitter.
hit={ |position,buf,amp=0.3,hold=0.1,pan=0,rate=1,wet=0.03,role=\detail,shift=0|
    var index=hitCounts.at(role) ? 0, bar=position.div(4).asInteger;
    var local=position%4, delta=0, accent=1;
    var phrase=[0,0.004,-0.003,0.008,-0.004,0.006,-0.002,0.011].wrapAt(bar);
    hitCounts.put(role,index+1);
    if([\backbeat,\clap].includes(role)) {
        // The second backbeat hangs back, then the following bar catches it.
        delta=[0.012,0.025,0.007,0.016,0.018,0.029,0.009,0.022].wrapAt(index)
            +(phrase*0.35);
        accent=[0.94,1.06,0.82,1.10,1.02,0.89,1.09,0.86].wrapAt(index);
    } {
        switch(role,
            \kick, {
                if(local<0.08) {
                    delta=[0,0.003,-0.002,0.005].wrapAt(bar); accent=1;
                } {
                    delta=[-0.012,0.009,-0.019,0.014,-0.007,0.011].wrapAt(index);
                    accent=[0.92,1.10,0.74,1.00,1.04,0.88].wrapAt(index);
                };
            },
            \shuffledHat, {
                delta=[-0.008,0.017,-0.004,0.028,0.006,-0.013,0.022,-0.006].wrapAt(index)+phrase;
                accent=[1.18,0.61,1.07,0.81,1.24,0.69,1.09,0.72].wrapAt(index);
            },
            \breakAnswer, {
                delta=[0.016,-0.011,0.025,-0.006].wrapAt(index)+(phrase*0.7);
                accent=[0.80,1.16,0.65,1.12].wrapAt(index);
            },
            \openHat, {
                delta=[0.014,0.026,0.008,0.020].wrapAt(index);
                accent=[1.12,0.72,1.08,0.86].wrapAt(index);
            },
            \ghostSnare, {
                delta=[-0.019,0.012,-0.025,0.008].wrapAt(index);
                accent=[0.70,1.13,0.58,0.96].wrapAt(index);
            },
            \threeStepOrbit, {
                delta=[0.018,-0.014,0.026,-0.009,0.011,-0.022].wrapAt(index)+(phrase*0.6);
                accent=[0.77,1.18,0.51,1.07,0.69,1.13].wrapAt(index);
            },
            \keyRattle, {
                delta=[-0.013,0.021,-0.006,0.028].wrapAt(index);
                accent=[0.96,0.56,1.12,0.71].wrapAt(index);
            },
            \tripletPickup, {
                // Lean into the middle tap, then let the last tap drag.
                delta=[-0.008,-0.014,0.014].wrapAt(index);
                accent=[0.64,0.92,1.15].wrapAt(index);
            }
        );
    };
    note.(position+((shift+delta)/beat),\htsHitV1,
        [\out,drums,\send,drumSend,\buf,buf,\amp,amp*accent,\hold,hold,
         \pan,pan,\rate,rate,\wet,wet],role);
};

definitions=[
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
    SynthDef(\htsVoiceV1,{ |out=18,send=22,freq=440,hold=0.24,amp=0.065,pan=0|
        var phase=Phasor.ar(0,freq*[0.999,1.001]*BufFrames.kr(11)/SampleRate.ir,0,BufFrames.kr(11));
        var raw=BufRd.ar(1,11,phase,1,4);
        var breath=BPF.ar(PinkNoise.ar(0.08),1800,0.4);
        var formant=LPF.ar(HPF.ar(raw,320),3600);
        var env=EnvGen.ar(Env([0,1,0.68,0],[0.023,hold,0.36],[1,-2,-5]),doneAction:2);
        var sound=Balance2.ar(formant[0]+breath,formant[1]+breath,pan)*env*amp;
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
    SynthDef(\htsPrintV1,{ |drums=24,tones=26,out=0,duration=21|
        var drum=In.ar(drums,2),music=In.ar(tones,2),fade;
        // Same fixed gain and fade on every stem; no independent normalization.
        fade=EnvGen.kr(Env([1,1,0,0],[(duration-1.2).max(0.1),0.65,0.55],[0,-4,0]),doneAction:2);
        Out.ar(out,LeakDC.ar(drum+music)*1.25*fade);
        Out.ar(out+2,LeakDC.ar(drum)*1.25*fade);
        Out.ar(out+4,LeakDC.ar(music)*1.25*fade);
    })
];
definitions.do { |definition| add.(0,[\d_recv,definition.asBytes]) };
paths.do { |path,index| add.(0,[\b_allocRead,index,path]) };
add.(0.02,[\g_new,group,0,0]);
add.(0.04,[\s_new,\htsDrumSpaceV1,1001,1,group]);
add.(0.04,[\s_new,\htsToneSpaceV1,1002,1,group]);
add.(0.04,[\s_new,\htsPrintV1,1003,1,group,\duration,finish-0.04]);
note.(0,\htsSurfaceV1,[\hold,32*beat],\surface);

bars.do { |bar|
    var base=bar*4, kickPositions, hats, root=roots[bar.div(2)];
    var variation=bar%4, thickness=if(bar>=4,1,0.88);
    // Two-bar kick sentences; no continuous four-on-the-floor pulse.
    kickPositions=[ [0,1.75,2.5], [0,0.75,2.5,3.5],
        [0,1.5,2.75], [0,1.75,2.5] ][variation];
    kickPositions.do { |pos,index|
        hit.(base+swung.(pos),0,if(index==0,0.77,0.60),0.30,0,
            if(index==0,0.95,0.98),0,\kick);
    };
    [1,3].do { |pos,index|
        hit.(base+pos,1,0.55,0.18,-0.045,if(index==0,0.96,1.02),0.08,\backbeat,0.007);
        hit.(base+pos,6,0.105,0.16,0.14,0.98,0.05,\clap,0.013);
    };
    hats=[ [0.5,0.75,1.5,2.25,2.5,3.25,3.75],
        [0.25,0.5,1.25,1.5,2.5,2.75,3.5,3.75],
        [0.5,1.25,1.5,1.75,2.5,3.25,3.5],
        [0.25,0.5,1.5,2.25,2.5,2.75,3.5] ][variation];
    hats.do { |pos,index|
        var strong=((pos*2).frac.abs<0.001),amp=if(strong,0.20,0.115)*thickness;
        hit.(base+swung.(pos),3,amp,[0.045,0.062,0.035].wrapAt(index),
            [-0.31,0.26,-0.18,0.34].wrapAt(index),[0.97,1.04,1,0.94].wrapAt(index),
            if(index%3==0,0.09,0.025),\shuffledHat,[-0.002,0.003,0,-0.001].wrapAt(index));
    };
    // An airy chopped break hit answers the short machine hat.
    [0.75,2.75].do { |pos,index|
        if((bar+index)%3!=2) {
            hit.(base+swung.(pos),7,0.14,0.065,if(index==0,0.39,-0.35),
                [0.93,1.06].wrapAt(bar),0.10,\breakAnswer,0.004);
        };
    };
    hit.(base+2.5,4,0.095,if(bar.odd,0.14,0.095),0.24,0.91,0.08,\openHat,0.004);
    if(bar.odd) {
        hit.(base+swung.(2.75),2,0.15,0.095,-0.12,0.86,0.10,\ghostSnare,-0.002);
    };
    // Bass holds across some drum gaps, then makes a small answer of its own.
    [[0,root,0.47,0.30],[1.75,root,0.19,0.22],[2.5,root+7,0.28,0.21],
        [3.5,if(bar.odd,root+12,root),0.13,0.18]].do { |n|
        note.(base+swung.(n[0])+0.025,\htsBassV1,
            [\freq,n[1].midicps,\hold,n[2],\amp,n[3]],\bass);
    };
};

// A quiet 3-in-16 line crosses the stable backbeat. It is phrased, not ubiquitous.
43.do { |index|
    var pos=0.25+(index*0.75),bar=pos.div(4),within=pos%4;
    if(pos<31.8 and: { (index%4!=2) and: { (within-1).abs>0.18 and: {(within-3).abs>0.18} } }) {
        hit.(swung.(pos),if(index%3==0,9,5),if(bar<4,0.085,0.12),0.075,
            if(index.even,-0.43,0.40),[0.81,1.04,0.93,1.11].wrapAt(index),
            0.15,\threeStepOrbit,if(index.even,0.004,-0.003));
    };
};
// Key rattles occupy a different rhythmic layer and appear in the second half.
[17.375,18.75,21.375,22.75,25.375,26.75,29.375].do { |pos,index|
    hit.(pos,8,0.085,0.075,if(index.even,0.50,-0.48),
        [0.8,0.96,1.1].wrapAt(index),0.16,\keyRattle);
};
// One triplet pickup near the end; the final backbeat remains in place.
[30.25,30.25+(1/6),30.25+(2/6)].do { |pos,index|
    hit.(pos,2,[0.075,0.10,0.14][index],0.055,[-0.22,0.10,0.26][index],
        [1.08,1.02,0.95][index],0.12,\tripletPickup);
};

voicings.do { |chord,index|
    chord.do { |midi,voice|
        note.(index*8+(voice*0.021),\htsChordV1,
            [\freq,midi.midicps,\hold,2.6,\amp,0.048,
             \pan,[-0.35,0.28,-0.16,0.36][voice],\seed,800+(index*4)+voice],\chord);
    };
};
// A sparse original vowel phrase; no sampled artist melody or lyrics.
[[2.5,73,0.18],[3.25,68,0.30],[6.75,64,0.35],
 [10.5,73,0.15],[11.25,69,0.34],[14.75,66,0.32],
 [18.5,73,0.18],[19.25,76,0.30],[22.75,71,0.35],
 [26.5,68,0.16],[27.25,66,0.28],[30.75,64,0.40]].do { |n,index|
    note.(n[0],\htsVoiceV1,[\freq,n[1].midicps,\hold,n[2],
        \amp,if(index%3==2,0.075,0.065),\pan,if(index%3==2,0.14,-0.12)],\vowelPhrase);
};

add.(finish-0.08,[\n_free,group]);
paths.size.do { |index| add.(finish-0.04,[\b_free,index]) };
add.(finish,[0]);
score=Score.new; score.score=rows.asArray; score.sort;
score.write(output,TempoClock.new(1));
if(trace.notNil) {
    File.use(trace,"w",{ |file|
        file.write("seconds\tbeat\tsynth\trole\tcontrols\n");
        events.asArray.sort { |a,b| a[0]<b[0] }.do { |event|
            file.write(event.collect(_.asString).join(Char.tab)++Char.nl);
        };
    });
};
["HTS_STUMBLE_V3_EXPORTED",bpm,"bars",bars,"events",events.size,
    "start",lead,"musicEnd",musicEnd,"duration",finish].postln;
0.exit;
} { |error| error.reportError; 1.exit };
)

