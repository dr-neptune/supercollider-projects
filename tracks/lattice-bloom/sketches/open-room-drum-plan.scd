// KOL-37. Original sparse drum composition; no reference-recording samples.
// Hit columns: sixteenth, sample index, amp, hold seconds, rate, pan,
// highpass Hz, room send, drive. Reuses the prepared eight Tanzbar samples.
(
var hits=List.new,hit;
hit={ |step,index,amp,hold,rate=1,pan=0,hp=100,send=0.7,drive=3|
    hits.add([step,index,amp,hold,rate,pan,hp,send,drive]);
};

4.do { |cell|
    var at=cell*32;
    // Two-bar anchor, asymmetric answers. Strong kick at the first downbeat;
    // bass rhythm stays untouched, so some bass notes stand alone in the gaps.
    [0,6.5,18,27].do { |step,i|
        hit.(at+step,0,if(i==0,0.68,0.52),0.36,if(i==0,0.94,1.02),0,28,0.13,2.7);
    };
    if(cell!=2) {hit.(at+14.5,0,0.32,0.20,1.13,0,38,0.08,3.5)};
    // Half-time backbeat: low snare body plus a delayed, wider clap crack.
    [8,24].do { |step,i|
        var pan=if(i==0,-0.13,0.14);
        hit.(at+step,1,0.57,0.68,0.79,pan,145,1.12,4.8);
        hit.(at+step+0.13,6,0.22,0.46,0.91,pan.neg,640,1.35,3.8);
    };
    // Only four timekeeping gestures per two bars; leave air for the room.
    [3.5,15,21.5,30].do { |step,i|
        hit.(at+step,if(i==3,4,3),if(i==3,0.12,0.095),
            if(i==3,0.63,0.10),if(i==3,0.71,0.86),
            [-0.62,0.54,0.43,-0.48][i],2200,0.65,2.5);
    };
    hit.(at+11.5,7,0.27,0.44,0.72,-0.40,110,0.90,3.8);
    if(cell.odd) {
        hit.(at+29,7,0.22,0.38,0.91,0.46,160,0.85,4.1);
        hit.(at+31.25,5,0.18,0.15,0.68,-0.58,850,1.15,5.0);
    };
    // One left/right splinter before the last two-bar return, not a constant roll.
    if(cell==3) {
        hit.(at+22.5,2,0.16,0.21,1.23,0.63,700,0.75,5.5);
        hit.(at+23.25,5,0.14,0.12,0.83,-0.61,950,0.90,5.0);
    };
};
hit.(128,0,0.68,0.36,0.94,0,28,0.13,2.7);

[1,2].do { |channels|
    SynthDef(("lbOpenTanz"++channels).asSymbol, { |out=0,room=0,buf=0,
        amp=0.3,rate=1,hold=0.4,pan=0,highpass=100,send=0.7,drive=3|
        var raw=PlayBuf.ar(channels,buf,BufRateScale.kr(buf)*rate,1,0,0);
        var env=EnvGen.ar(Env.linen(0.0005,(hold-0.0205).max(0.005),0.020),doneAction:2);
        var body=HPF.ar(LeakDC.ar(raw),highpass);
        var crushed=(body*drive).tanh/drive.sqrt;
        var shaped=LPF.ar((body*0.24)+(crushed*0.76),10500);
        var stereo=if(channels==1) {Pan2.ar(shaped,pan)}
            {Balance2.ar(shaped[0],shaped[1],pan)};
        stereo=stereo*env*amp;
        Out.ar(out,stereo);
        Out.ar(room,stereo*send);
    }).asSynthDesc;
};

SynthDef(\lbOpenDrumRoom, { |in=0,out=0|
    var source=LPF.ar(HPF.ar(In.ar(in,2),190),6400);
    var excite=(source*2.6).tanh/1.55;
    var early=DelayC.ar(excite,0.2,[0.021,0.037]);
    var reflections=AllpassC.ar(early,0.2,[0.071,0.113],0.53);
    var late=JPverb.ar(early,t60:2.8,damp:0.42,size:2.6,earlyDiff:0.62,
        modDepth:0.045,modFreq:0.47,low:0.45,mid:1,high:0.55,lowcut:350,highcut:2900);
    var room=(reflections*0.28)+(late*0.86);
    var dirt=HPF.ar(LPF.ar((room*4.2).tanh/2.05,5700),210);
    var mid=(dirt[0]+dirt[1])*0.5,side=(dirt[0]-dirt[1])*0.70;
    var duck=1/(1+(Amplitude.kr(Mix(source),0.003,0.16)*3));
    Out.ar(out,LeakDC.ar([mid+side,mid-side])*0.58*duck);
}).asSynthDesc;

~lbDrums=(tail:8.6,hits:hits,synthNames:[\lbOpenTanz1,\lbOpenTanz2,\lbOpenDrumRoom]);
)
