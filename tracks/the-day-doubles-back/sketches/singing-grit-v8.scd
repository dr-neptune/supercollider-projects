// Throat Current, singing-grit audition, pass 8.
// Octave/fifth resonances and a delayed bloom around the existing distorted riff.
// All section and event positions use quarter-note beats at 64 BPM.
// Evaluate the block for live playback.
// Set THROAT_SCORE_OSC to export the identical phrase for scsynth -N at 48 kHz.
(
var dir = thisProcess.nowExecutingPath.dirname, path, drumPaths;
var exportPath = "THROAT_SCORE_OSC".getenv;
var effectMix = ("THROAT_MEMORY_FX".getenv ? "1").asFloat.clip(0,1);
var beautyMix = ("THROAT_BEAUTY".getenv ? "1").asFloat.clip(0,1);
var beat = 60/64, defs, phrase, lead = 0.10, end = 28;
path = dir.dirname +/+ "samples/reverbera-850916-mono.wav";
drumPaths = ["kick_10", "snare_16", "hihat_05", "tom_04"].collect { |name|
    dir.dirname +/+ "samples/tanzbar/wa_tanzbar_" ++ name ++ ".wav"
};
([path] ++ drumPaths).do { |file|
    if(File.exists(file).not) { Error("Missing sample " ++ file).throw };
};

defs = [
    SynthDef(\tcGrain, { |out, bloomOut, buf, hz=55, pos=1, glide=0.12, rate=0.55, hold=1, amp=1, seed=1|
        var env = EnvGen.ar(Env.linen(0.018, hold, 0.08, 1, -3), doneAction:2);
        var center = Line.kr(pos, pos+glide, hold) / BufDur.kr(buf);
        var jitter, l, r, body, bodyEnv;
        RandSeed.ir(1,seed);
        jitter = LFNoise2.kr([8.3, 9.1]) * (0.032 / BufDur.kr(buf));
        l = GrainBuf.ar(1, Impulse.ar(26.3), 0.095, buf, rate, center+jitter[0], 4);
        r = GrainBuf.ar(1, Impulse.ar(23.9,0.47), 0.110, buf, rate*1.005, center+jitter[1], 4);
        Out.ar(out, [l,r] * env * amp);
        body=Mix(BPF.ar((l+r)*env*0.5,hz*[2,4,6,8,12],0.018)
            *[0.45,0.80,1,0.70,0.35]);
        body=(body*18).tanh*0.35;
        bodyEnv=EnvGen.ar(Env([0,1],[0.10],-3));
        Out.ar(bloomOut,Pan2.ar(body,0)*bodyEnv*env*amp);
    }),
    SynthDef(\tcVowel, { |out, send, buf, pos=7.63, rate=1, hold=0.4, amp=2, throw=0.6,
        archiveSend=0, archiveThrow=0|
        var env=EnvGen.ar(Env.linen(0.018,hold,0.068,1,-3), doneAction:2);
        var v=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate,startPos:pos*BufSampleRate.kr(buf));
        v=v*env*amp;
        Out.ar(out,Pan2.ar(v,-0.09));
        Out.ar(send,Pan2.ar(v*throw,0.27));
        Out.ar(archiveSend,Pan2.ar(v*archiveThrow,0.27));
    }),
    SynthDef(\tcFloor, { |out, hz=55, hold=1, amp=0.7|
        var env=EnvGen.ar(Env.linen(0.008,hold,0.078,1,-4),doneAction:2);
        var sag=EnvGen.kr(Env([1.018,1],[0.08],-4));
        var core=SinOsc.ar(hz*sag)*0.53;
        var edge=LPF.ar(VarSaw.ar(hz*sag,0,0.36)+Saw.ar(hz*1.5,0.37),1150);
        Out.ar(out,[core,edge*0.36]*env*amp);
    }),
    // The sample/envelope structure follows the project's Tanzbar player.
    SynthDef(\tcGrooveDrum, { |out, send, buf, amp=0.5, rate=1, hold=0.5,
        pan=0, highpass=30, lowpass=6500, throw=0.1, archiveSend=0, archiveThrow=0|
        var raw = PlayBuf.ar(1, buf, BufRateScale.kr(buf) * rate);
        var env = EnvGen.ar(Env.linen(0.0005, hold, 0.025), doneAction:2);
        var filtered = LPF.ar(HPF.ar(LeakDC.ar(raw), highpass), lowpass);
        var stereo = Pan2.ar(filtered * env * amp, pan);
        Out.ar(out, stereo);
        Out.ar(send, HPF.ar(stereo, 180) * throw);
        Out.ar(archiveSend, HPF.ar(stereo, 180) * archiveThrow);
    }),
    SynthDef(\tcMotionPrint, { |in, out=0, tape, level=1, tapeMix=0,
        t_splice=0, fb=0.78, color=1100, wet=0.34, fade=1,
        archiveFb=0.42, archiveColor=1550, archiveSpeed=1, archiveWet=0.34,
        memory=0, fxMix=1, sliceMix=0.20, chop=0, focus=1100, cloud=0.20, beauty=1|
        var grains=In.ar(in,2), floor=In.ar(in+2,2), voice=In.ar(in+4,2);
        var send=In.ar(in+6,2), loops=LocalIn.ar(4), ret, delays, fuzz, mix, head, origin, back;
        var drums=In.ar(in+8,2), drumBody, softReturn, roomInput, room;
        var grainBody, bassBody;
        var archiveSend=In.ar(in+10,2), archive, archiveTimes, archiveDelays;
        var archiveTape=LocalBuf(144000,2).clear, archiveHead, triggers, ages, origins, slices;
        var moving, pulse, cloudReturn, processed, memoryReturn, memoryMix;
        var body=In.ar(in+12,2), bodyRoom, bloomReturn;
        ret=loops.copyRange(0,1);
        archive=loops.copyRange(2,3);
        // The linear loop has fixed half-beat/one-beat delays and bounded gain.
        delays=DelayC.ar((send*2)+(ret.reverse*Lag.kr(fb,2).clip(0,0.90)),1.5,[0.46875,0.9375]);
        ret=LeakDC.ar(LPF.ar(HPF.ar(delays,90),Lag.kr(color,3).clip(700,1450)));
        // This second loop follows A's original nonlinear feedback and sends.
        archiveTimes=([0.3516,0.46875]*Lag.kr(archiveSpeed,2))
            + SinOsc.kr([0.13,0.17],0,0.0009);
        archiveDelays=DelayC.ar(archiveSend+(archive.reverse*Lag.kr(archiveFb,2)),1.5,archiveTimes);
        archive=LeakDC.ar(LPF.ar((HPF.ar(archiveDelays,160)*2.15).tanh*0.74,Lag.kr(archiveColor,3)));
        LocalOut.ar(ret++archive);

        // Overlapping half-speed reverse slices continually reread this loop.
        archiveHead=Phasor.ar(0,1,0,BufFrames.kr(archiveTape));
        BufWr.ar(archive,archiveTape,archiveHead);
        triggers=Impulse.ar(64/60*2,[0,0.5]);
        ages=Sweep.ar(triggers,1);
        origins=Latch.ar(archiveHead,triggers)-256;
        slices=Mix(2.collect { |i|
            var position=(origins[i]-(ages[i]*SampleRate.ir*0.5)).wrap(0,BufFrames.kr(archiveTape)-1);
            var window=((ages[i]/0.46875).clip(0,1)*pi).sin.squared;
            BufRd.ar(2,archiveTape,position,1,4)*window
        });
        moving=XFade2.ar(archive,slices,Lag.kr(sliceMix,0.3)*2-1);
        moving=RLPF.ar(moving,Lag.kr(focus,0.45)*SinOsc.kr(0.12).range(0.85,1.15),0.68);
        pulse=LFPulse.kr(64/60*4,0,0.42).range(0.12,1).lag(0.015);
        moving=moving*((1-Lag.kr(chop,0.1))+(pulse*Lag.kr(chop,0.1)));
        cloudReturn=FreeVerb2.ar(moving[0],moving[1],1,0.90,0.86);
        cloudReturn=HPF.ar(LPF.ar(cloudReturn,1800),130);
        processed=(moving*0.68)+(cloudReturn*Lag.kr(cloud,0.5));
        memoryReturn=XFade2.ar(BLowPass4.ar(archive,2350)*Lag.kr(archiveWet,2),
            processed,Lag.kr(fxMix,0.2)*2-1);
        memoryMix=Lag.kr(memory,0.45);
        grainBody=BLowPass4.ar(HPF.ar(grains,75),1050);
        bassBody=LPF.ar(floor[1],700);
        fuzz=((grainBody*5).tanh*0.70)+((bassBody*2.2).tanh*0.35);
        fuzz=BLowPass4.ar(BPeakEQ.ar(fuzz,950,0.8,-2),1600);
        softReturn=(ret*1.1).tanh/1.1;
        roomInput=fuzz+(softReturn*0.15);
        room=FreeVerb2.ar(roomInput[0],roomInput[1],1,0.68,0.9);
        room=HPF.ar(LPF.ar(room,1200),180)*0.14;
        bodyRoom=FreeVerb2.ar(body[0],body[1],1,0.82,0.78);
        bodyRoom=LPF.ar(DelayC.ar(bodyRoom,0.1,0.045),1800);
        bloomReturn=(body*0.80)+(bodyRoom*0.32);
        drumBody = (drums*0.78) + (LPF.ar((HPF.ar(drums,95)*2.8).tanh,3200)*0.035);
        mix=LeakDC.ar(fuzz + floor[0] + (voice*0.34) + drumBody
            + (softReturn*Lag.kr(wet,2)*(1-memoryMix)) + room + (memoryReturn*memoryMix)
            + (bloomReturn*beauty));
        head=Phasor.ar(0,1,0,BufFrames.kr(tape));
        BufWr.ar(mix,tape,head);
        origin=Latch.ar(head,T2A.ar(t_splice));
        back=BufRd.ar(2,tape,(origin-128-Sweep.ar(T2A.ar(t_splice),SampleRate.ir*0.89)).wrap(0,BufFrames.kr(tape)-1),1,4);
        Out.ar(out,Limiter.ar(XFade2.ar(mix,back,Lag.kr(tapeMix,0.009)*2-1)
            *Lag.kr(level,0.008)*Lag.kr(fade,1.1)*0.69,0.89,0.005));
    }),
    SynthDef(\tcObject, { |out, send, archiveSend, buf, pos=0, rate=1,
        hold=0.12, amp=0.4, pan=0, lowpass=1800, throw=0.2|
        var start=pos.clip(0,BufDur.kr(buf)-SampleDur.ir);
        var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate,
            startPos:start*BufSampleRate.kr(buf));
        var env=EnvGen.ar(Env.linen(0.008,hold,0.04,1,-4),doneAction:2);
        var body=LPF.ar(HPF.ar(LeakDC.ar(raw),90),lowpass);
        var stereo=Pan2.ar(body*env*amp,pan);
        Out.ar(out,stereo);
        Out.ar(send,stereo*throw);
        Out.ar(archiveSend,stereo*throw);
    })
];

// The recording passes from rough phonation around 1–3 s to an A vowel around 7.8 s.
// Times below are in beats; sample positions are in seconds.
phrase = { |group, bus, vocal, tape, master, drums|
    var rows=List.new, add, riff, vowel, edit, hit, object;
    var theme, seven, five, nine, answer, objectMotif;
    var notesAt, objectsAt, bar, memoryArc, splice;
    add={ |b,msg| rows.add([lead+(b*beat),msg]) };
    edit={ |b,params| add.(b,[\n_set,master]++params) };
    riff={ |b,len,semi,pos,amp=1.0,drift=0.21|
        var hz=55*semi.midiratio, h=len*beat;
        add.(b,[\s_new,\tcGrain,-1,0,group,\out,bus,\buf,vocal,\pos,pos,
            \glide,drift,\rate,0.50*semi.midiratio,\hold,h,\amp,amp,
            \seed,110+(b*16).asInteger,\bloomOut,bus+12,\hz,hz]);
        add.(b,[\s_new,\tcFloor,-1,0,group,\out,bus+2,\hz,hz,
            \hold,h*0.93,\amp,0.72]);
    };
    vowel={ |b,pos,rate,len,amp,send=0.20,archiveThrow=0.9|
        add.(b,[\s_new,\tcVowel,-1,0,group,\out,bus+4,\send,bus+6,\buf,vocal,
            \pos,pos,\rate,rate,\hold,len*beat,\amp,amp,\throw,send,
            \archiveSend,bus+10,\archiveThrow,archiveThrow]);
    };
    hit={ |b,kind,amp,rate,hold,pan=0,highpass=30,lowpass=6500,send=0.1,archiveThrow|
        add.(b,[\s_new,\tcGrooveDrum,-1,0,group,\out,bus+8,\send,bus+6,
            \buf,drums[kind],\amp,amp,\rate,rate,\hold,hold,\pan,pan,
            \highpass,highpass,\lowpass,lowpass,\throw,send,
            \archiveSend,bus+10,\archiveThrow,archiveThrow ? send]);
    };
    object={ |b,buffer,pos,rate,hold,amp,pan=0,lowpass=1800,send=0.25|
        add.(b,[\s_new,\tcObject,-1,0,group,\out,bus+8,
            \send,bus+6,\archiveSend,bus+10,\buf,buffer,
            \pos,pos,\rate,rate,\hold,hold,\amp,amp,\pan,pan,
            \lowpass,lowpass,\throw,send]);
    };
    // Original ten-note theme. Later appearances stretch or reframe this phrase.
    theme=[
        [0.75,1.56,0,1.06,1.40,0.73], [2.75,0.45,1,2.13,1.17,0.21],
        [3.5,0.27,0,1.45,1.36,0.21], [4,1.8,0,1.08,1.44,0.91],
        [6.5,0.63,1,2.17,1.34,0.21], [7.48,0.33,0,1.5,1.42,0.21],
        [8,2.80,0,1.25,1.64,3.98], [12,0.83,1,2.21,1.20,0.21],
        [13,0.57,0,1.12,1.37,0.21], [15.25,0.47,0,1.52,1.30,0.21]
    ];
    seven=[
        [0,0.55,0,1.06,1.35,0.30], [0.75,0.30,0,1.45,1.20,0.16],
        [1.5,0.64,1,2.13,1.28,0.21], [2.5,0.30,0,1.52,1.30,0.16],
        [3,0.20,0,1.12,1.12,0.10]
    ];
    five=[
        [0,1.1,0,1.08,1.42,0.70], [1.5,0.52,3,1.50,1.12,0.23],
        [2.5,0.40,1,2.17,1.25,0.20], [3.5,0.48,0,1.12,1.35,0.20],
        [4.25,0.32,-5,1.25,1.30,0.40]
    ];
    nine=[
        [0,0.62,0,1.06,1.4,0.23], [1,0.28,0,1.52,1.18,0.13],
        [1.5,0.38,3,1.45,1.20,0.16], [2.5,0.55,1,2.13,1.25,0.28],
        [3.5,0.27,0,1.12,1.35,0.15], [4,0.18,-5,1.25,1.18,0.10]
    ];
    // Closing gestures return first, then lead back toward the theme's opening.
    answer=[
        [0,0.47,0,1.52,1.30,0.21], [1,0.57,0,1.12,1.37,0.21],
        [2,0.83,1,2.21,1.20,0.21], [3.25,1.40,0,1.25,1.55,1.80],
        [5,0.33,0,1.50,1.42,0.21], [5.75,0.63,1,2.17,1.34,0.21],
        [7,0.70,0,1.08,1.40,0.70]
    ];
    objectMotif=[
        [0,vocal,1.07,0.45,0.11,1.10,-0.60,1100],
        [0.375,drums[1],0.08,-0.70,0.09,0.36,0.55,2200],
        [1.125,drums[3],0.23,0.32,0.40,0.24,-0.20,900],
        [1.75,vocal,7.85,-0.50,0.15,0.70,0.65,1500],
        [2.25,drums[2],0.045,0.50,0.08,0.13,-0.70,2400],
        [3.5,vocal,2.30,0.375,0.22,0.90,0.10,900]
    ];
    notesAt={ |b,notes,stretch=1,transpose=0,weight=1|
        notes.do { |note|
            riff.(b+(note[0]*stretch),note[1]*stretch,note[2]+transpose,
                note[3],note[4]*weight,note[5]);
        };
    };
    objectsAt={ |b,stretch=1,weight=1,direction=1|
        objectMotif.do { |item|
            object.(b+(item[0]*stretch),item[1],item[2],item[3]*direction,
                item[4]*stretch,item[5]*weight,item[6],item[7]);
        };
    };
    bar={ |b,span=4,weight=1,hatStep=1|
        hit.(b,0,0.90*weight,0.94,0.55,0,25,3200,0);
        hit.(b+span-0.5,0,0.68*weight,0.94,0.55,0,25,3200,0);
        hit.(b+(span/2)+0.045,1,0.67*weight,0.82,0.70,-0.05,110,6500,0.10,0.20);
        (span/hatStep).floor.asInteger.do { |i|
            hit.(b+(i*hatStep)+0.025,2,
                [0.095,0.065,0.08,0.06].wrapAt(i)*weight,
                0.86,0.15,0.22,850,5400,0.035);
        };
    };
    memoryArc={ |b,span=8,strength=1,release=0.875|
        edit.(b,[\memory,strength,\archiveFb,0.79,\archiveColor,2700,
            \archiveSpeed,1.30,\sliceMix,0.20,\chop,0,\focus,700,\cloud,0.20]);
        edit.(b+(span*0.25),[\sliceMix,0.78,\focus,1400,\cloud,0.42]);
        edit.(b+(span*0.50),[\sliceMix,0.55,\chop,0.85,\focus,1900,\cloud,0.24]);
        edit.(b+(span*0.75),[\sliceMix,0.85,\chop,0.20,\focus,650,\cloud,0.58,
            \archiveFb,0.61,\archiveColor,1450,\archiveSpeed,0.91]);
        edit.(b+(span*release),[\memory,0]);
    };
    splice={ |b,span=0.5,blend=1|
        edit.(b,[\t_splice,1,\tapeMix,blend]);
        edit.(b+span,[\tapeMix,0]);
    };

    rows.add([0,[\s_new,\tcMotionPrint,master,1,group,\in,bus,\tape,tape,
        \fxMix,effectMix,\beauty,beautyMix]]);

    // 0–8. Small recorded objects introduce the phrase before a low pulse appears.
    edit.(0,[\fb,0.68,\wet,0.22,\archiveFb,0.60,\archiveColor,1400,\level,0.82]);
    objectsAt.(0,1,0.85,1);
    objectsAt.(4,0.80,0.65,-1);
    hit.(2.75,0,0.42,0.72,0.65,0,25,1800,0);
    riff.(6.25,0.28,0,1.06,0.55,0.14);
    riff.(7.20,0.18,1,2.13,0.70,0.10);
    splice.(5.50,0.65,0.90);

    // 8–24. Four bars establish the accepted low theme and slow groove.
    edit.(8,[\level,1,\fb,0.84,\color,1250,\wet,0.42,
        \archiveFb,0.69,\archiveColor,2400,\archiveSpeed,1]);
    notesAt.(8,theme);
    4.do { |i| bar.(8+(i*4),4,1,1) };
    hit.(10.75,0,0.72,0.94,0.55,0,25,3200,0);
    hit.(18.75,0,0.72,0.94,0.55,0,25,3200,0);
    vowel.(13.73,6.20,0.73,0.24,2.05);
    vowel.(18.30,7.63,1,0.28,3.85,0.65,1.20);

    // 24–38. Four 7/8 bars pull the same attacks across changing pedal tones.
    edit.(24,[\archiveFb,0.82,\archiveColor,3200,\archiveSpeed,1.04]);
    4.do { |i|
        var b=24+(i*3.5);
        notesAt.(b,seven,1,[0,-5,3,0][i],0.95);
        bar.(b,3.5,[0.90,1,0.85,1][i],0.5);
    };
    objectsAt.(28,0.50,0.32,-1);
    vowel.(36.4,7.63,1,0.18,2.1,0.65,1.20);
    splice.(35.7,0.9,0.7);

    // 38–46. The accepted processed-feedback episode opens into empty space.
    memoryArc.(38,8,1);
    hit.(38,0,0.50,0.94,0.55,0,25,3200,0);
    hit.(42,0,0.50,0.94,0.55,0,25,3200,0);

    // 46–61. Three 5/4 bars answer the theme, moving through E, A and C.
    edit.(46,[\archiveFb,0.68,\archiveColor,2200,\archiveSpeed,1,\fb,0.84,\wet,0.42]);
    3.do { |i|
        var b=46+(i*5);
        notesAt.(b,five,1,[-5,0,3][i],0.95);
        bar.(b,5,0.95,1);
        object.(b+3.25,drums[3],0.18,-0.55,0.25,0.23,-0.3,1200);
    };
    vowel.(53.6,6.20,0.65,0.16,1.60,0.15,0.70);
    splice.(60.1,0.6,1);
    edit.(60.78,[\level,0]);
    edit.(61,[\level,0.82]);

    // 61–70. Three short object sequences are spliced into a nine-beat chamber.
    objectsAt.(61,0.65,0.95,-1);
    objectsAt.(64,0.50,0.75,1);
    objectsAt.(67,0.45,1.10,-1);
    memoryArc.(61,8,0.45);
    [62.125,64.75,66.5,68.2].do { |b| splice.(b,0.28,0.90) };
    edit.(69.35,[\level,0]);
    edit.(70,[\level,1,\memory,0,\archiveFb,0.72,\archiveColor,2100,\archiveSpeed,1]);

    // 70–90. The opening theme expands by 5/4 and sinks to an E pedal.
    notesAt.(70,theme,1.25,-5,0.95);
    4.do { |i| bar.(70+(i*5),5,0.92,1) };
    vowel.(77.16,6.20,0.65,0.24,1.8,0.20,0.9);
    vowel.(82.88,7.63,0.75,0.28,2.6,0.50,1.1);
    objectsAt.(85.5,0.7,0.25,1);

    // 90–110. The meter changes 7/8, 5/8, 9/8, 7/8, then 6/4.
    edit.(90,[\archiveFb,0.82,\archiveColor,2800,\archiveSpeed,1.04,\wet,0.46]);
    notesAt.(90,seven,1,0,0.90);
    notesAt.(93.5,five,0.5,3,0.85);
    notesAt.(96,nine,1,-5,0.95);
    notesAt.(100.5,seven,1,0,0.90);
    notesAt.(104,answer,0.75,0,1);
    [[90,3.5],[93.5,2.5],[96,4.5],[100.5,3.5],[104,6]].do { |meter|
        bar.(meter[0],meter[1],0.92,0.5);
    };
    objectsAt.(96.75,0.40,0.40,-1);
    object.(103.75,vocal,2.30,-0.25,0.45,0.75,0.6,1100);
    splice.(108.5,0.8,0.85);
    edit.(109.5,[\level,0]);
    edit.(110,[\level,1]);

    // 110–128. The theme's closing gestures lead against alternating 4/4 and 3/4.
    edit.(110,[\archiveFb,0.70,\archiveColor,2200,\archiveSpeed,1,\wet,0.38]);
    notesAt.(110,answer,1,0,0.95);
    notesAt.(118,answer,1,3,0.90);
    [[110,4],[114,3],[117,4],[121,3],[124,4]].do { |meter|
        bar.(meter[0],meter[1],0.88,1);
    };
    riff.(126,1.20,0,1.08,1.30,0.70);
    vowel.(127.1,7.63,1,0.12,1.90,0.5,1.1);
    object.(116.75,drums[1],0.11,-0.4,0.30,0.30,-0.7,1500);

    // 128–141. A higher fragmented line is gradually absorbed by its own returns.
    notesAt.(128,seven,1,7,0.65);
    notesAt.(131.5,seven,1,3,0.68);
    notesAt.(135,five,0.5,0,0.70);
    notesAt.(137.5,seven,1,-5,0.72);
    memoryArc.(128,12,0.58);
    [[128,3.5],[131.5,3.5],[135,2.5],[137.5,3.5]].do { |meter|
        bar.(meter[0],meter[1],0.55,0.5);
    };
    objectsAt.(133,0.55,0.65,-1);
    objectsAt.(138,0.45,0.80,1);
    splice.(139.5,0.75,1);
    edit.(140.7,[\level,0]);

    // 141–165. The main theme, object motif and dotted-quarter tom cycle converge.
    edit.(141,[\level,1,\memory,0,\archiveFb,0.83,\archiveColor,3000,
        \archiveSpeed,1.07,\fb,0.88,\color,1400,\wet,0.46]);
    notesAt.(141,theme,1,0,1);
    notesAt.(157,answer,1,0,1);
    6.do { |i| bar.(141+(i*4),4,1,0.5) };
    12.do { |i|
        hit.(141+(i*1.5),3,0.19,[0.78,0.68].wrapAt(i),0.42,
            [-0.25,0.25].wrapAt(i),65,2600,0.16);
    };
    objectsAt.(142,0.75,0.45,1);
    objectsAt.(147.5,0.50,0.55,-1);
    objectsAt.(154,0.65,0.60,1);
    vowel.(151.30,7.63,1,0.28,3.85,0.65,1.20);
    memoryArc.(157,7,0.42);
    splice.(149.5,0.45,0.65);
    splice.(163.75,0.65,1);
    edit.(164.5,[\level,0]);

    // 165–181. The original phrase returns as the drum density falls away.
    edit.(165,[\level,1,\memory,0,\archiveFb,0.72,\archiveColor,2000,
        \archiveSpeed,1,\fb,0.82,\color,1150,\wet,0.38]);
    notesAt.(165,theme,1,0,0.92);
    [1,0.80,0.65,0.45].do { |weight,i| bar.(165+(i*4),4,weight,1) };
    vowel.(170.73,6.20,0.73,0.20,1.7,0.20,0.9);
    objectsAt.(176.5,0.65,0.32,-1);

    // 181–188. The opening objects return backwards inside the last feedback bloom.
    riff.(181,0.70,0,1.06,0.55,0.14);
    objectsAt.(181,1.25,0.75,-1);
    memoryArc.(181,6,0.80,1.5);
    vowel.(184,7.63,0.5,0.12,1.10,0.45,1.20);
    splice.(183.5,1.5,1);
    edit.(186.25,[\memory,0.65,\sliceMix,0.9,\chop,0,\focus,650,\cloud,0.58]);
    edit.(187,[\fb,0.12,\archiveFb,0.08,\archiveColor,900]);
    edit.(187.4,[\fade,0]);
    // Retain the original prelude and first theme, then allow a four-second release.
    rows=rows.select { |event| event[0]<24 }.asList;
    rows.add([25,[\n_set,master,\fade,0]]);
    rows.asArray.sortBy(0)
};

if(exportPath.notNil) {
    var rows=List.new;
    defs.do { |d| rows.add([0,[\d_recv,d.asBytes]]) };
    rows.add([0,[\b_allocRead,0,path]]); rows.add([0,[\b_alloc,1,144000,2]]);
    drumPaths.do { |file,i| rows.add([0,[\b_allocRead,2+i,file]]) };
    rows.add([0.01,[\g_new,2000,0,0]]);
    phrase.(2000,16,0,1,2001,[2,3,4,5]).do { |e| rows.add([e[0]+0.04,e[1]]) };
    rows.add([end-0.2,[\n_free,2000]]);
    rows.add([end-0.1,[\b_free,0]]); rows.add([end-0.08,[\b_free,1]]);
    4.do { |i| rows.add([end-0.06,[\b_free,2+i]]) };
    rows.add([end,[0]]);
    Score.new.score_(rows.asArray).sort.write(exportPath,TempoClock.new(1));
    "THROAT_CURRENT_EXPORTED".postln; 0.exit;
} {
    // Keep ownership through any pending bundles before freeing buffer/bus IDs.
    var server=s, task, group, bus, buffers=[], stop, emergency;
    var state=(stopped:false, freed:false, ready:false, reason:nil);
    if(~tcGrooveStop.notNil) { ~tcGrooveStop.value(\reload) };
    stop={ |reason=\manual|
        state[\stopped]=true;
        state[\ready]=false;
        state[\reason]=reason;
        if(task.notNil and: { task !== thisThread }) { task.stop };
        // CmdPeriod clears scheduled callbacks. Its handler rearms cleanup.
        SystemClock.sched(server.latency+0.06,{
            if(state[\freed].not) {
                if(group.notNil and: {state[\reason]!=\emergency}) {group.free};
                buffers.do(_.free);
                if(bus.notNil) {bus.free};
                state[\freed]=true;
                CmdPeriod.remove(emergency);
                ["THROAT_GROOVE_CLEANED",state[\reason]].postln;
            };
            nil
        });
    };
    emergency={stop.value(\emergency)};
    ~tcGroove=state;
    ~tcGrooveStop=stop;
    CmdPeriod.add(emergency);
    server.waitForBoot {
        if(state[\stopped].not) {
            task=Routine({
                var master, last=0;
                defs.do { |d| server.sendMsg(\d_recv,d.asBytes) };
                buffers=[Buffer.read(server,path),Buffer.alloc(server,(server.sampleRate*3).asInteger,2)];
                buffers=buffers++drumPaths.collect { |file| Buffer.read(server,file) };
                bus=Bus.audio(server,14);
                group=Group.head(server);
                master=server.nextNodeID;
                "THROAT_GROOVE_LOADING".postln;
                server.sync;
                state[\ready]=true;
                "THROAT_GROOVE_PLAYING".postln;
                phrase.(group.nodeID,bus.index,buffers[0].bufnum,buffers[1].bufnum,
                    master,buffers.copyRange(2,5).collect(_.bufnum)).do { |event|
                    (event[0]-last).wait;
                    server.sendBundle(server.latency,event[1]);
                    last=event[0];
                };
                (end-last+server.latency).wait;
                stop.value(\natural);
            }).play(SystemClock);
        };
    };
};
)
