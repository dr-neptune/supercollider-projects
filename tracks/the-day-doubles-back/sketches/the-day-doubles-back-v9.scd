// Throat Current, bright experimental freak-folk audition, pass 9.
// Eight 6/4 bars at 108 BPM, followed by the release. All event positions are quarters.
// Native PlayBuf/Pluck/GrainBuf instruments with a private feedback and tape bus.
// THROAT_SCORE_OSC exports the same 33-second performance for scsynth -N.
(
var dir=thisProcess.nowExecutingPath.dirname, path, drumPaths, harpPaths;
var exportPath="THROAT_SCORE_OSC".getenv;
var beat=60/108, lead=0.10, end=33, defs, phrase;
var roots=[437.52069,519.88530,654.91452,781.55560,982.91090,1170.07670];
path=dir.dirname +/+ "samples/reverbera-850916-mono.wav";
drumPaths=["kick_10","snare_16","hihat_05","tom_04"].collect { |name|
    dir.dirname +/+ "samples/tanzbar/wa_tanzbar_" ++ name ++ ".wav"
};
harpPaths=["A4","C5","E5","G5","B5","D6"].collect { |name|
    dir.dirname +/+ "samples/harp-v1/KSHarp_" ++ name ++ "_mf.wav"
};
([path]++drumPaths++harpPaths).do { |file|
    if(File.exists(file).not) {Error("Missing sample "++file).throw};
};

defs=[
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
    SynthDef(\tfPrint, { |in, out=0, tape, fb=0.60, wet=0.34, room=0.16,
        t_splice=0, tapeMix=0, tapeRate=1, level=1, fade=1, color=3900|
        var strings=In.ar(in,2)+In.ar(in+2,2);
        var voice=In.ar(in+4,2), send=In.ar(in+6,2), drums=In.ar(in+8,2);
        var loop=LocalIn.ar(2), returns, space, dry, mix, head, origin, cut, output;
        returns=DelayC.ar(send+(loop.reverse*Lag.kr(fb,0.4).clip(0,0.84)),1.5,
            [0.4166667,0.5555556]);
        returns=LeakDC.ar(LPF.ar(HPF.ar(returns,200),Lag.kr(color,0.3)));
        returns=(returns*1.25).tanh/1.25;
        LocalOut.ar(returns);
        dry=strings+voice+drums;
        space=FreeVerb2.ar((strings+(voice*0.5))[0],(strings+(voice*0.5))[1],1,0.68,0.48);
        mix=LeakDC.ar(dry+(returns*Lag.kr(wet,0.2))+(space*room));
        head=Phasor.ar(0,1,0,BufFrames.kr(tape));
        BufWr.ar(mix,tape,head);
        origin=Latch.ar(head,T2A.ar(t_splice))-128;
        cut=BufRd.ar(2,tape,(origin-(Sweep.ar(T2A.ar(t_splice),SampleRate.ir)*tapeRate))
            .wrap(0,BufFrames.kr(tape)-1),1,4);
        output=XFade2.ar(mix,cut,(Lag.kr(tapeMix,0.012)*2)-1);
        Out.ar(out,Limiter.ar(output*Lag.kr(level,0.008)*Lag.kr(fade,0.45)*0.90,0.88,0.005));
    })
];

phrase={ |group, bus, vocal, tape, master, drums, harps|
    var rows=List.new, add, edit, pluck, string, vowel, hit, splice;
    var chords, basses, pattern, phraseNotes, phraseTimes;
    add={ |b,msg| rows.add([lead+(b*beat),msg]) };
    edit={ |b,params| add.(b,[\n_set,master]++params) };
    pluck={ |b,note,amp=1.2,pan=0,reverse=0,length=0.35,throw=0.25|
        var hz=note.midicps, index=roots.collect { |root| (hz/root).log.abs }.minIndex;
        add.(b,[\s_new,\tfHarp,-1,0,group,\out,bus,\send,bus+6,\buf,harps[index],
            \rate,hz/roots[index],\amp,amp,\pan,pan,\reverse,reverse,\length,length,
            \hold,2.5,\release,1.5,\throw,throw]);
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
    splice={ |b,duration,mix=0.8,rate=1|
        edit.(b,[\t_splice,1,\tapeMix,mix,\tapeRate,rate]);
        edit.(b+duration,[\tapeMix,0]);
    };
    add.(0,[\s_new,\tfPrint,master,1,group,\in,bus,\tape,tape]);
    // Dadd9, Gmaj7, D/F#, Aadd9. The return grows out of Em9 through G and A to D.
    chords=[[69,74,78,81,76],[67,71,74,78,81],[66,69,74,76,81],[69,73,76,81,83],
        [67,71,76,78,83],[67,71,74,78,81],[69,73,76,81,83],[69,74,78,81,86]];
    basses=[50,43,54,45,52,43,45,50];
    pattern=[0,0.72,1.48,2.52,3.03,3.76,4.52,5.18,5.63];
    8.do { |bar|
        var b=bar*6, chord=chords[bar];
        if(bar!=4) {
            pattern.do { |offset,i|
                pluck.(b+offset,chord.wrapAt([0,2,1,3,0,4,2,3,1][i]),
                    [1.70,0.85,1.10,1.35,1.55,0.85,1.10,1.15,0.75][i],
                    [-0.40,0.30,-0.14,0.48,-0.30].wrapAt(i));
            };
            [0,1.5,3,4.5].do { |offset,i|
                string.(b+offset,basses[bar]+[0,12,7,12][i],
                    [0.82,0.32,0.54,0.30][i],-0.10,1.6);
            };
            hit.(b,0,0.30,1.45,0.15,0,35,1800,0.03);
            hit.(b+3.02,3,0.31,1.45,0.11,-0.22,130,3100,0.12);
            hit.(b+1.55,1,0.12,1.75,0.045,0.30,950,6000,0.07);
            hit.(b+4.57,1,0.10,1.90,0.038,-0.25,1100,6500,0.08);
            12.do { |i|
                hit.(b+(i*0.5)+[0.01,0.055,0.022].wrapAt(i),2,
                    [0.029,0.016,0.023].wrapAt(i),[1.15,1.26].wrapAt(i),0.036,
                    [0.32,-0.35,0.18].wrapAt(i),2400,8200,0.04);
            };
        };
    };
    // The old theme's ten onsets, expanded 1.5 times, become a plucked upper line.
    phraseTimes=[0.75,2.75,3.5,4,6.5,7.48,8,12,13,15.25]*1.5;
    phraseNotes=[74,76,74,78,79,78,81,83,81,78];
    phraseTimes.do { |b,i|
        pluck.(b,phraseNotes[i],2.15,0.12,0,0.35,0.30);
        if([0,3,6,8].includes(i)) {vowel.(b+0.16,phraseNotes[i]-12,0.24,0.85,-0.25)};
    };
    // Brief fragments answer one another in the open spaces of the string pattern.
    [[4.7,78],[5.2,81],[10.1,74],[10.8,78],[16.3,81],[17.0,78],[20.6,76],[22.7,81]].do { |n,i|
        vowel.(n[0],n[1],0.13,[0.65,0.85].wrapAt(i),[-0.48,0.48].wrapAt(i));
    };
    pluck.(10.8,86,1.7,0.65,1,0.42,0.4);
    splice.(11.5,0.34,0.68,0.75);
    pluck.(22.7,83,2.3,-0.65,1,0.65,0.6);

    // Fifth bar unfolds into a short musique-concrete interruption.
    edit.(24,[\fb,0.80,\wet,0.76,\room,0.25]);
    splice.(24,0.80,0.92,0.5);
    [[24.8,83],[25.15,78],[25.8,76],[26.35,71],[27.1,78],[28.35,83]].do { |n,i|
        pluck.(n[0],n[1],2.0,[-0.70,0.65].wrapAt(i),1,[0.24,0.42].wrapAt(i),0.6);
    };
    [[25,76],[25.32,83],[25.65,78],[26.7,71],[27.0,78],[28.1,76]].do { |n,i|
        vowel.(n[0],n[1],0.07,1.10,[-0.6,0.6].wrapAt(i),0.65);
    };
    hit.(26.2,3,0.22,2.5,0.07,0.25,180,5200,0.5);
    hit.(27.8,1,0.12,0.65,0.08,-0.35,950,4600,0.65);
    splice.(26.9,0.42,0.90,2);
    splice.(28.5,0.8,1,1);
    edit.(29.5,[\level,0]);
    edit.(29.68,[\level,1]);
    edit.(30,[\fb,0.58,\wet,0.36,\room,0.18]);

    // Return with rising hocketed vowels and a final open D sonority.
    [[30.15,74],[31.0,78],[32.1,81],[33.5,78],[34.3,74],[35.1,71],
        [36.15,76],[37.1,81],[38.3,83],[39.7,81],[40.7,76],[41.6,73],
        [42.2,74],[43.1,78],[44.2,81]].do { |n,i|
        vowel.(n[0],n[1],0.20,[0.95,0.75,1.0].wrapAt(i),[-0.38,0.38].wrapAt(i));
    };
    pluck.(35.0,86,1.7,-0.55,1,0.48,0.48);
    splice.(40.9,0.45,0.75,1.5);
    [62,69,74,78,81].do { |note,i|
        string.(45.0+(i*0.065),note,0.30,[-0.35,0.35].wrapAt(i),2.7);
    };
    [74,78,81].do { |note,i| vowel.(45.2+(i*0.12),note,0.48,0.60,[-0.3,0,0.3][i],0.6) };
    edit.(47.5,[\fb,0.72,\wet,0.57]);
    edit.(51,[\fb,0.18,\wet,0.45]);
    edit.(53,[\fade,0]);
    rows.asArray.sortBy(0)
};

// The lifecycle below shares the established Throat Current ownership scheme.
if(exportPath.notNil) {
    var rows=List.new;
    defs.do { |d| rows.add([0,[\d_recv,d.asBytes]]) };
    rows.add([0,[\b_allocRead,0,path]]); rows.add([0,[\b_alloc,1,144000,2]]);
    (drumPaths++harpPaths).do { |file,i| rows.add([0,[\b_allocRead,2+i,file]]) };
    rows.add([0.01,[\g_new,2000,0,0]]);
    phrase.(2000,16,0,1,2001,[2,3,4,5],[6,7,8,9,10,11]).do { |e| rows.add([e[0]+0.04,e[1]]) };
    rows.add([end-0.2,[\n_free,2000]]);
    12.do { |i| rows.add([end-0.06,[\b_free,i]]) };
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
                var master,last=0;
                defs.do { |d| server.sendMsg(\d_recv,d.asBytes) };
                buffers=[Buffer.read(server,path),Buffer.alloc(server,(server.sampleRate*3).asInteger,2)];
                buffers=buffers++(drumPaths++harpPaths).collect { |file| Buffer.read(server,file) };
                bus=Bus.audio(server,10);
                group=Group.head(server);
                master=server.nextNodeID;
                "THROAT_GROOVE_LOADING".postln;
                server.sync;
                state[\ready]=true;
                "THROAT_GROOVE_PLAYING".postln;
                phrase.(group.nodeID,bus.index,buffers[0].bufnum,buffers[1].bufnum,
                    master,buffers.copyRange(2,5).collect(_.bufnum),
                    buffers.copyRange(6,11).collect(_.bufnum)).do { |event|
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
