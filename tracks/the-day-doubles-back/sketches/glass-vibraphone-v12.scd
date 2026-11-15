// Throat Current — glass and soft-mallet chord audition, V12.
// Four 6/4 theme bars at 108 BPM, followed by the release.
// THROAT_TIMBRE=glass (default) or vibes selects the chord instrument.
// THROAT_SCORE_OSC exports the 20-second offline score.
(
var dir=thisProcess.nowExecutingPath.dirname, path, drumPaths, harpPaths, glassPath, vibePaths;
var exportPath="THROAT_SCORE_OSC".getenv;
var timbre=("THROAT_TIMBRE".getenv ? "glass").asSymbol;
var subMix=("THROAT_SUB_MIX".getenv ? "1").asFloat.clip(0,1);
var beat=60/108, lead=0.10, end, defs, phrase;
var roots=[437.52069,519.88530,654.91452,781.55560,982.91090,1170.07670];
var vibeRoots=[261.625343125194,329.6284879815646,391.9639852013414,493.82654413751885,587.3189547496222,698.457637696415];
if([\glass,\vibes].includes(timbre).not) {Error("Unknown THROAT_TIMBRE "++timbre).throw};
end=20;
path=dir.dirname +/+ "samples/reverbera-850916-mono.wav";
drumPaths=["kick_10","snare_16","hihat_05","tom_04"].collect { |name|
    dir.dirname +/+ "samples/tanzbar/wa_tanzbar_" ++ name ++ ".wav"
};
harpPaths=["A4","C5","E5","G5","B5","D6"].collect { |name|
    dir.dirname +/+ "samples/harp-v1/KSHarp_" ++ name ++ "_mf.wav"
};
glassPath=dir.dirname +/+ "samples/glass-resonator-v1/glass.wav";
vibePaths=["Vibes_soft_C3_v1_rr2_Main.wav","Vibes_soft_E3_v1_rr2_Main.wav","Vibes_soft_G3_v1_rr1_Main.wav","Vibes_soft_B3_v1_rr1_Main.wav","Vibes_soft_D4_v1_rr1_Main.wav","Vibes_soft_F4_v1_rr1_Main.wav"].collect { |name|
    dir.dirname +/+ "samples/vibraphone-v1" +/+ name
};
([path,glassPath]++drumPaths++harpPaths++vibePaths).do { |file|
    if(File.exists(file).not) {Error("Missing sample "++file).throw};
};

defs=[
    SynthDef(\tfGlass, { |out, send, buf, hz=440, amp=1, pan=0,
        hold=0.58, release=0.50, throw=0.25|
        var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf));
        var contact=raw*EnvGen.ar(Env.perc(0.001,0.025,1,-6));
        var body=Mix(Ringz.ar(contact,hz*[1,2.71,5.4],[1.2,0.42,0.18])*[1,0.12,0.035]);
        var env=EnvGen.ar(Env.linen(0.001,hold,release,1,-4),doneAction:2);
        var sig=LPF.ar(HPF.ar((body*0.047567169)+(contact*0.008918844),100),5400);
        sig=Pan2.ar(sig*env*amp,pan);
        Out.ar(out,sig);
        Out.ar(send,sig*throw);
    }),
    SynthDef(\tfVibes, { |out, send, buf, rate=1, amp=1, pan=0,
        hold=0.58, release=0.50, throw=0.25|
        var raw=PlayBuf.ar(2,buf,BufRateScale.kr(buf)*rate);
        var env=EnvGen.ar(Env.linen(0.001,hold,release,1,-4),doneAction:2);
        var sig=LPF.ar(HPF.ar(raw,90),6200)*env*amp*1.597515790;
        sig=Balance2.ar(sig[0],sig[1],pan);
        Out.ar(out,sig);
        Out.ar(send,sig*throw);
    }),
    SynthDef(\tfHarp, { |out, send, buf, rate=1, amp=1, pan=0,
        hold=2.5, release=1.5, throw=0.20, reverse=0, length=0.4|
        var speed=rate*Select.kr(reverse,[1,-1]);
        var start=Select.kr(reverse,[0,length*BufSampleRate.kr(buf)*rate]);
        var raw=PlayBuf.ar(2,buf,BufRateScale.kr(buf)*speed,startPos:start);
        var env=EnvGen.ar(Env.linen(0.002,hold,release,1,-4),doneAction:2);
        var backEnv=EnvGen.ar(Env([0,1,0],[length*0.8,length*0.2],[2,-3]));
        var sig=HPF.ar(raw,75)*Select.ar(reverse,[env,backEnv])*amp;
        sig=Balance2.ar(sig[0],sig[1],pan);
        Out.ar(out,sig);
        Out.ar(send,sig*throw);
    }),
    SynthDef(\tfString, { |out, send, hz=146.832, amp=0.4, pan=0,
        decay=2.2, throw=0.16, seed=1|
        var noise, string, body, envelope;
        RandSeed.ir(1,seed);
        noise=LPF.ar(WhiteNoise.ar(0.6),6500);
        string=Pluck.ar(noise,Impulse.kr(0),0.05,hz.reciprocal,decay,0.35);
        body=string+(BPF.ar(string,[190,420,920],0.35).sum*0.35);
        body=(body*0.82)+(LPF.ar((body*4).tanh,2600)*0.10);
        envelope=EnvGen.ar(Env.linen(0.001,decay,0.5),doneAction:2);
        body=Pan2.ar(HPF.ar(body,48)*envelope*amp,pan);
        Out.ar(out,body);
        Out.ar(send,body*throw);
    }),
    SynthDef(\tfVowel, { |out, send, buf, hz=440, pos=7.68, hold=0.3,
        amp=1, pan=0, throw=0.4, seed=1|
        var env=EnvGen.ar(Env.linen(0.015,hold,0.10,1,-3),doneAction:2);
        var center, grain, sig;
        RandSeed.ir(1,seed);
        center=(pos+LFNoise2.kr(4,0.016))/BufDur.kr(buf);
        grain=GrainBuf.ar(1,Impulse.ar(26),0.085,buf,hz/440,center,4);
        sig=HPF.ar(LPF.ar((grain*1.8).tanh/1.8,4300),150);
        sig=Pan2.ar(sig*env*amp,pan);
        Out.ar(out,sig);
        Out.ar(send,sig*throw);
    }),
    // Same recorded drum voice as V7/V8, now using short, light, higher-pitched hits.
    SynthDef(\tfDrum, { |out, send, buf, amp=0.2, rate=1, hold=0.1,
        pan=0, highpass=30, lowpass=6500, throw=0.1|
        var raw=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate);
        var env=EnvGen.ar(Env.linen(0.0005,hold,0.025),doneAction:2);
        var filtered=LPF.ar(HPF.ar(LeakDC.ar(raw),highpass),lowpass);
        var stereo=Pan2.ar(filtered*env*amp,pan);
        Out.ar(out,stereo);
        Out.ar(send,HPF.ar(stereo,180)*throw);
    }),
    // Adapted from instruments/round-bass.scd. One node owns the mono bass line.
    SynthDef(\tfSub, { |out, send, hz=36.708, amp=0, t_hit=0,
        decay=1.2, slide=0.025, tone=0.7|
        var freq=Lag.kr(hz,slide);
        var env=EnvGen.ar(Env.perc(0.008,decay,1,-3),t_hit);
        var strike=EnvGen.kr(Env.perc(0.003,0.20,1,-5),t_hit);
        var fundamental=SinOsc.ar(freq)*0.82;
        var harmonics=(LFTri.ar(freq*2,1)*0.26)+(VarSaw.ar(freq,0,0.35)*0.10);
        var rounded=RLPF.ar(harmonics,180+(strike*900),0.7)*tone;
        var body=LeakDC.ar(LPF.ar(((fundamental+rounded)*1.7).tanh*0.70,1500),0.9995);
        var signal=Pan2.ar(body*env*amp,0);
        Out.ar(out,signal);
        Out.ar(send,HPF.ar(signal,230)*0.06);
    }),
    SynthDef(\tfPrint, { |in, out=0, tape, fb=0.60, wet=0.34, room=0.16,
        t_splice=0, tapeMix=0, tapeRate=1, tapeLoop=0, level=1, fade=1, color=3900,
        longMix=0, reverseMix=0, flutter=0, chop=0, subLevel=1.68|
        var strings=In.ar(in,2)+In.ar(in+2,2);
        var voice=In.ar(in+4,2), send=In.ar(in+6,2), drums=In.ar(in+8,2);
        var sub=In.ar(in+10,2), loop=LocalIn.ar(2), feed, short, long, returns;
        var memory=LocalBuf(192000,2).clear, memoryHead, triggers, ages, origins, reverse;
        var pulse, textured, space, dry, mix, head, origin, travel, cut, output;
        feed=send+(loop.reverse*Lag.kr(fb,0.6).clip(0,0.84));
        short=DelayC.ar(feed,1.5,[0.4166667,0.5555556]);
        long=DelayC.ar(feed,1.5,[0.8333333,1.1111111]);
        returns=XFade2.ar(short,long,(Lag.kr(longMix,0.8)*2)-1);
        returns=LeakDC.ar(LPF.ar(HPF.ar(returns,200),Lag.kr(color,0.5)));
        returns=(returns*1.25).tanh/1.25;
        LocalOut.ar(returns);
        memoryHead=Phasor.ar(0,1,0,BufFrames.kr(memory));
        BufWr.ar(returns,memory,memoryHead);
        triggers=Impulse.ar(3.6,[0,0.5]);
        ages=Sweep.ar(triggers,1);
        origins=Latch.ar(memoryHead,triggers)-256;
        reverse=Mix(2.collect { |i|
            var position=(origins[i]-(ages[i]*SampleRate.ir*0.5)).wrap(0,BufFrames.kr(memory)-1);
            var window=((ages[i]/0.2777778).clip(0,1)*pi).sin.squared;
            BufRd.ar(2,memory,position,1,4)*window
        });
        textured=XFade2.ar(returns,HPF.ar(reverse,210),(Lag.kr(reverseMix,0.3)*2)-1);
        textured=DelayC.ar(textured,0.02,0.006+(SinOsc.kr([0.71,0.89])*0.0012*flutter));
        pulse=LFPulse.kr(7.2,0,0.45).range(0.15,1).lag(0.008);
        textured=textured*((1-Lag.kr(chop,0.2))+(pulse*Lag.kr(chop,0.2)));
        dry=strings+voice+drums;
        space=FreeVerb2.ar((strings+(voice*0.5))[0],(strings+(voice*0.5))[1],1,0.68,0.48);
        mix=LeakDC.ar(dry+(textured*Lag.kr(wet,0.2))+(space*Lag.kr(room,0.5)));
        head=Phasor.ar(0,1,0,BufFrames.kr(tape));
        BufWr.ar(mix,tape,head);
        origin=Latch.ar(head,T2A.ar(t_splice))-128;
        travel=Sweep.ar(T2A.ar(t_splice),SampleRate.ir)*tapeRate;
        travel=Select.ar(tapeLoop>0,[travel,travel.mod(tapeLoop.max(0.01)*SampleRate.ir)]);
        cut=BufRd.ar(2,tape,(origin-travel).wrap(0,BufFrames.kr(tape)-1),1,4);
        output=XFade2.ar(mix,cut,(Lag.kr(tapeMix,0.012)*2)-1)+(sub*subLevel);
        Out.ar(out,Limiter.ar(output*Lag.kr(level,0.008)*Lag.kr(fade,0.45)*0.90,0.88,0.005));
    })
];

phrase={ |group, bus, vocal, tape, master, drums, harps, subNode, glass, vibes|
    var rows=List.new, add, edit, pluck, chordNote, string, vowel, hit, splice, sub;
    var folkBar, bassBar, theme, echoArc, scatter, chords, voicings, basses, lowRoots, pattern;
    var phraseNotes, phraseTimes;
    add={ |b,msg| rows.add([lead+(b*beat),msg]) };
    edit={ |b,params| add.(b,[\n_set,master]++params) };
    pluck={ |b,note,amp=1.2,pan=0,reverse=0,length=0.35,throw=0.25,hold=2.5,release=1.5|
        var hz=note.midicps, index=roots.collect { |root| (hz/root).log.abs }.minIndex;
        add.(b,[\s_new,\tfHarp,-1,0,group,\out,bus,\send,bus+6,\buf,harps[index],
            \rate,hz/roots[index],\amp,amp,\pan,pan,\reverse,reverse,\length,length,
            \hold,hold,\release,release,\throw,throw]);
    };
    chordNote={ |b,note,amp,pan,hold,release|
        var hz=note.midicps, index=vibeRoots.collect { |root| (hz/root).log.abs }.minIndex;
        var message=if(timbre==\glass) {
            [\s_new,\tfGlass,-1,0,group,\buf,glass,\hz,hz]
        } {
            [\s_new,\tfVibes,-1,0,group,\buf,vibes[index],\rate,hz/vibeRoots[index]]
        };
        add.(b,message++[\out,bus,\send,bus+6,\amp,amp,\pan,pan,
            \hold,hold,\release,release,\throw,0.25]);
    };
    string={ |b,note,amp=0.6,pan=0,decay=1.7|
        add.(b,[\s_new,\tfString,-1,0,group,\out,bus+2,\send,bus+6,\hz,note.midicps,
            \amp,amp,\pan,pan,\decay,decay,\seed,900+(b*100).asInteger]);
    };
    vowel={ |b,note,hold=0.20,amp=0.9,pan=0,throw=0.45|
        add.(b,[\s_new,\tfVowel,-1,0,group,\out,bus+4,\send,bus+6,\buf,vocal,
            \hz,note.midicps,\pos,7.68,\hold,hold,\amp,amp,\pan,pan,\throw,throw,
            \seed,500+(b*100).asInteger]);
    };
    hit={ |b,kind,amp,rate,hold,pan=0,highpass=30,lowpass=6500,throw=0.1|
        add.(b,[\s_new,\tfDrum,-1,0,group,\out,bus+8,\send,bus+6,\buf,drums[kind],
            \amp,amp,\rate,rate,\hold,hold,\pan,pan,\highpass,highpass,\lowpass,lowpass,\throw,throw]);
    };
    sub={ |b,note,amp=0.14,decay=1.1,slide=0.025,tone=0.7|
        add.(b,[\n_set,subNode,\hz,note.midicps,\amp,amp*subMix,
            \decay,decay,\slide,slide,\tone,tone,\t_hit,1]);
    };
    splice={ |b,duration,mix=0.8,rate=1,repeat=0|
        edit.(b,[\t_splice,1,\tapeMix,mix,\tapeRate,rate,\tapeLoop,repeat]);
        edit.(b+duration,[\tapeMix,0]);
    };
    chords=[[69,74,78,81,76],[67,71,74,78,81],[66,69,74,76,81],[69,73,76,81,83],
        [67,71,76,78,83],[67,71,74,78,81],[69,73,76,81,83],[69,74,78,81,86]];
    // D6/9, Gmaj9, Dmaj9/F#, A13sus4. The fourth-bar suspension resolves below.
    voicings=[[62,69,71,76,78],[62,66,69,71,74],
        [62,69,73,76,78],[62,67,71,76,78]];
    basses=[50,43,54,45,52,43,45,50];
    lowRoots=[26,31,30,33,28,31,33,26];
    pattern=[0,0.72,1.48,2.52,3.03,3.76,4.52,5.18,5.63];
    phraseTimes=[0.75,2.75,3.5,4,6.5,7.48,8,12,13,15.25]*1.5;
    phraseNotes=[74,76,74,78,79,78,81,83,81,78];
    folkBar={ |b,index,weight=1,stretch=1,percussion=1|
        var chord=chords.wrapAt(index), root=basses.wrapAt(index);
            // Existing strong accents become lightly rolled five-note chord strokes.
            [0,1.48,3.03,4.52].do { |offset,stroke|
                var notes=voicings.wrapAt(index).copy;
                if(index==3 and: {offset>=3}) {notes[0]=61};
                notes.do { |note,voice|
                    var delay=if(stroke.even,voice,4-voice)*0.011;
                    var amplitude=1.45*[0.75,0.85,0.80,0.85,1.0][voice]
                        *[1,0.72,0.90,0.70][stroke]*weight;
                    chordNote.(b+(offset*stretch)+(delay/beat),note,amplitude,
                        [-0.32,-0.16,0,0.16,0.32][voice],
                        0.58*stretch,0.50*stretch);
                };
            };
        [0,1.5,3,4.5].do { |offset,i|
            string.(b+(offset*stretch),root+[0,12,7,12][i],
                [0.82,0.32,0.54,0.30][i]*weight,-0.10,1.6);
        };
        if(percussion>0) {
            hit.(b,0,0.30*weight*percussion,1.45,0.15,0,35,1800,0.03);
            hit.(b+(3.02*stretch),3,0.31*weight*percussion,1.45,0.11,-0.22,130,3100,0.12);
            hit.(b+(1.55*stretch),1,0.12*weight*percussion,1.75,0.045,0.30,950,6000,0.07);
            hit.(b+(4.57*stretch),1,0.10*weight*percussion,1.90,0.038,-0.25,1100,6500,0.08);
            12.do { |i|
                hit.(b+((i*0.5+[0.01,0.055,0.022].wrapAt(i))*stretch),2,
                    [0.029,0.016,0.023].wrapAt(i)*weight*percussion,
                    [1.15,1.26].wrapAt(i),0.036,[0.32,-0.35,0.18].wrapAt(i),2400,8200,0.04);
            };
        };
    };
    bassBar={ |b,index,weight=1,stretch=1|
        var root=lowRoots.wrapAt(index);
        sub.(b,root,0.145*weight,1.15*stretch);
        sub.(b+(2.25*stretch),root+7,0.088*weight,0.24,0.045);
        sub.(b+(3*stretch),root,0.13*weight,0.86*stretch);
        sub.(b+(5.25*stretch),root+12,0.09*weight,0.23,0.07,0.85);
    };
    echoArc={ |b,span=12|
        edit.(b,[\fb,0.75,\wet,0.53,\color,3200,\longMix,0.2,\room,0.22]);
        edit.(b+(span*0.25),[\longMix,0.85,\reverseMix,0.55,\color,2400]);
        edit.(b+(span*0.5),[\fb,0.82,\reverseMix,0.85,\flutter,0.65,\chop,0.6]);
        edit.(b+(span*0.75),[\color,5100,\reverseMix,0.25,\chop,0.85]);
        edit.(b+span-0.25,[\fb,0.60,\wet,0.34,\longMix,0,\reverseMix,0,\flutter,0,\chop,0,\room,0.16]);
    };
    scatter={ |b,index,weight=1|
        [0,0.35,1.0,1.55,2.3,3.55].do { |offset,i|
            var note=chords.wrapAt(index).wrapAt(i);
            pluck.(b+offset,note,1.9*weight,[-0.7,0.65].wrapAt(i),1,[0.24,0.42].wrapAt(i),0.6);
            vowel.(b+offset+0.17,note,0.07,0.75*weight,[0.5,-0.5].wrapAt(i),0.65);
        };
    };
    theme={ |start,weight=1,bassWeight=1|
        8.do { |bar|
            if(bar!=4) {
                folkBar.(start+(bar*6),bar,weight);
                bassBar.(start+(bar*6),bar,bassWeight);
            };
        };
        phraseTimes.do { |b,i|
            if([0,3,6,8].includes(i)) {
                vowel.(start+b+0.16,phraseNotes[i]-12,0.24,0.85*weight,-0.25);
            };
        };
        [[4.7,78],[5.2,81],[10.1,74],[10.8,78],[16.3,81],[17.0,78],[20.6,76],[22.7,81]].do { |n,i|
            vowel.(start+n[0],n[1],0.13,[0.65,0.85].wrapAt(i)*weight,[-0.48,0.48].wrapAt(i));
        };
        pluck.(start+10.8,86,1.7*weight,0.65,1,0.42,0.4);
        splice.(start+11.5,0.34,0.68,0.75);
        pluck.(start+22.7,83,2.3*weight,-0.65,1,0.65,0.6);
        echoArc.(start+24,6);
        splice.(start+24,0.8,0.92,0.5);
        scatter.(start+24.8,4,weight);
        sub.(start+26.4,40,0.10*bassWeight,0.35,0.12);
        splice.(start+26.9,0.42,0.9,2,0.11);
        splice.(start+28.5,0.8,1,1);
        edit.(start+29.5,[\level,0]);
        edit.(start+29.68,[\level,1]);
        [[30.15,74],[31.0,78],[32.1,81],[33.5,78],[34.3,74],[35.1,71],
            [36.15,76],[37.1,81],[38.3,83],[39.7,81],[40.7,76],[41.6,73],
            [42.2,74],[43.1,78],[44.2,81]].do { |n,i|
            vowel.(start+n[0],n[1],0.20,[0.95,0.75,1.0].wrapAt(i)*weight,[-0.38,0.38].wrapAt(i));
        };
        pluck.(start+35,86,1.7*weight,-0.55,1,0.48,0.48);
        splice.(start+40.9,0.45,0.75,1.5);
        [62,69,74,78,81].do { |note,i|
            string.(start+45+(i*0.065),note,0.30*weight,[-0.35,0.35].wrapAt(i),2.7);
        };
    };
    add.(0,[\s_new,\tfPrint,master,1,group,\in,bus,\tape,tape]);
    add.(0,[\s_new,\tfSub,subNode,0,group,\out,bus+10,\send,bus+6]);

    // Export only the first four theme bars, including the original tape gesture.
    theme.(0);
    rows=rows.select { |event| event[0]<(lead+(24*beat)) }.asList;
    edit.(29,[\fb,0.12,\fade,0]);
    rows.asArray.sortBy(0)
};

// The lifecycle below shares the established Throat Current ownership scheme.
if(exportPath.notNil) {
    var rows=List.new;
    defs.do { |d| rows.add([0,[\d_recv,d.asBytes]]) };
    rows.add([0,[\b_allocRead,0,path]]); rows.add([0,[\b_alloc,1,144000,2]]);
    (drumPaths++harpPaths++[glassPath]++vibePaths).do { |file,i| rows.add([0,[\b_allocRead,2+i,file]]) };
    rows.add([0.01,[\g_new,2000,0,0]]);
    phrase.(2000,16,0,1,2001,[2,3,4,5],[6,7,8,9,10,11],2002,12,[13,14,15,16,17,18]).do { |e| rows.add([e[0]+0.04,e[1]]) };
    rows.add([end-0.2,[\n_free,2000]]);
    19.do { |i| rows.add([end-0.06,[\b_free,i]]) };
    rows.add([end,[0]]);
    Score.new.score_(rows.asArray).sort.write(exportPath,TempoClock.new(1));
    "THROAT_CURRENT_EXPORTED".postln; 0.exit;
} {
    var server=s, task, group, bus, buffers=[], stop, emergency;
    var state=(stopped:false,freed:false,ready:false,reason:nil);
    if(~tcGrooveStop.notNil) {~tcGrooveStop.value(\reload)};
    stop={ |reason=\manual|
        state[\stopped]=true;
        state[\ready]=false;
        state[\reason]=reason;
        if(task.notNil and: {task !== thisThread}) {task.stop};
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
                var master,subNode,last=0;
                defs.do { |d| server.sendMsg(\d_recv,d.asBytes) };
                buffers=[Buffer.read(server,path),Buffer.alloc(server,(server.sampleRate*3).asInteger,2)];
                buffers=buffers++(drumPaths++harpPaths++[glassPath]++vibePaths).collect { |file| Buffer.read(server,file) };
                bus=Bus.audio(server,12);
                group=Group.head(server);
                master=server.nextNodeID;
                subNode=server.nextNodeID;
                "THROAT_GROOVE_LOADING".postln;
                server.sync;
                state[\ready]=true;
                "THROAT_GROOVE_PLAYING".postln;
                phrase.(group.nodeID,bus.index,buffers[0].bufnum,buffers[1].bufnum,
                    master,buffers.copyRange(2,5).collect(_.bufnum),
                    buffers.copyRange(6,11).collect(_.bufnum),subNode,buffers[12].bufnum,
                    buffers.copyRange(13,18).collect(_.bufnum)).do { |event|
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
