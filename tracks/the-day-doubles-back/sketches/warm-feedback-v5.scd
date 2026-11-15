// Throat Current, warm-body and steady-feedback listening sketch, pass 5.
// Lower drive, separate grain/bass saturation, and decaying tempo-locked echoes.
// Sixteen bars at 64 BPM, followed by the feedback release.
// Evaluate the block for live playback.
// Set THROAT_SCORE_OSC to export the identical phrase for scsynth -N at 48 kHz.
(
var dir = thisProcess.nowExecutingPath.dirname, path, drumPaths;
var exportPath = "THROAT_SCORE_OSC".getenv;
var beat = 60/64, defs, phrase, lead = 0.10, end = 65.5;
path = dir.dirname +/+ "samples/reverbera-850916-mono.wav";
drumPaths = ["kick_10", "snare_16", "hihat_05", "tom_04"].collect { |name|
    dir.dirname +/+ "samples/tanzbar/wa_tanzbar_" ++ name ++ ".wav"
};
([path] ++ drumPaths).do { |file|
    if(File.exists(file).not) { Error("Missing sample " ++ file).throw };
};

defs = [
    SynthDef(\tcGrain, { |out, buf, pos=1, glide=0.12, rate=0.55, hold=1, amp=1, seed=1|
        var env = EnvGen.ar(Env.linen(0.018, hold, 0.08, 1, -3), doneAction:2);
        var center = Line.kr(pos, pos+glide, hold) / BufDur.kr(buf);
        var jitter, l, r;
        RandSeed.ir(1,seed);
        jitter = LFNoise2.kr([8.3, 9.1]) * (0.032 / BufDur.kr(buf));
        l = GrainBuf.ar(1, Impulse.ar(26.3), 0.095, buf, rate, center+jitter[0], 4);
        r = GrainBuf.ar(1, Impulse.ar(23.9,0.47), 0.110, buf, rate*1.005, center+jitter[1], 4);
        Out.ar(out, [l,r] * env * amp);
    }),
    SynthDef(\tcVowel, { |out, send, buf, pos=7.63, rate=1, hold=0.4, amp=2, throw=0.6|
        var env=EnvGen.ar(Env.linen(0.018,hold,0.068,1,-3), doneAction:2);
        var v=PlayBuf.ar(1,buf,BufRateScale.kr(buf)*rate,startPos:pos*BufSampleRate.kr(buf));
        v=v*env*amp;
        Out.ar(out,Pan2.ar(v,-0.09));
        Out.ar(send,Pan2.ar(v*throw,0.27));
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
        pan=0, highpass=30, lowpass=6500, throw=0.1|
        var raw = PlayBuf.ar(1, buf, BufRateScale.kr(buf) * rate);
        var env = EnvGen.ar(Env.linen(0.0005, hold, 0.025), doneAction:2);
        var filtered = LPF.ar(HPF.ar(LeakDC.ar(raw), highpass), lowpass);
        var stereo = Pan2.ar(filtered * env * amp, pan);
        Out.ar(out, stereo);
        Out.ar(send, HPF.ar(stereo, 180) * throw);
    }),
    SynthDef(\tcWarmPrint, { |in, out=0, tape, level=1, tapeMix=0,
        t_splice=0, fb=0.78, color=1100, wet=0.34, fade=1|
        var grains=In.ar(in,2), floor=In.ar(in+2,2), voice=In.ar(in+4,2);
        var send=In.ar(in+6,2), ret=LocalIn.ar(2), delays, fuzz, mix, head, origin, back;
        var drums=In.ar(in+8,2), drumBody, softReturn, roomInput, room;
        var grainBody, bassBody;
        // The linear loop has fixed half-beat/one-beat delays and bounded gain.
        delays=DelayC.ar((send*2)+(ret.reverse*Lag.kr(fb,2).clip(0,0.90)),1.5,[0.46875,0.9375]);
        ret=LeakDC.ar(LPF.ar(HPF.ar(delays,90),Lag.kr(color,3).clip(700,1450)));
        LocalOut.ar(ret);
        grainBody=BLowPass4.ar(HPF.ar(grains,75),1050);
        bassBody=LPF.ar(floor[1],700);
        fuzz=((grainBody*5).tanh*0.70)+((bassBody*2.2).tanh*0.35);
        fuzz=BLowPass4.ar(BPeakEQ.ar(fuzz,950,0.8,-2),1600);
        softReturn=(ret*1.1).tanh/1.1;
        roomInput=fuzz+(softReturn*0.15);
        room=FreeVerb2.ar(roomInput[0],roomInput[1],1,0.68,0.9);
        room=HPF.ar(LPF.ar(room,1200),180)*0.14;
        drumBody = (drums*0.78) + (LPF.ar((HPF.ar(drums,95)*2.8).tanh,3200)*0.035);
        mix=LeakDC.ar(fuzz + floor[0] + (voice*0.34) + drumBody
            + (softReturn*Lag.kr(wet,2)) + room);
        head=Phasor.ar(0,1,0,BufFrames.kr(tape));
        BufWr.ar(mix,tape,head);
        origin=Latch.ar(head,T2A.ar(t_splice));
        back=BufRd.ar(2,tape,(origin-128-Sweep.ar(T2A.ar(t_splice),SampleRate.ir*0.89)).wrap(0,BufFrames.kr(tape)-1),1,4);
        Out.ar(out,Limiter.ar(XFade2.ar(mix,back,Lag.kr(tapeMix,0.009)*2-1)
            *Lag.kr(level,0.008)*Lag.kr(fade,1.1)*0.69,0.89,0.005));
    })
];

// The recording passes from rough phonation around 1–3 s to an A vowel around 7.8 s.
// Times below are in beats; sample positions are in seconds.
phrase = { |group, bus, vocal, tape, master, drums|
    var rows=List.new, add, riff, vowel, edit, hit, motif;
    add={ |b,msg| rows.add([lead + (b*beat), msg]) };
    riff={ |b,len,semi,pos,amp=1.0,drift=0.21|
        var hz=55*semi.midiratio, h=len*beat;
        add.(b,[\s_new,\tcGrain,-1,0,group,\out,bus,\buf,vocal,\pos,pos,
            \glide,drift,\rate,0.50*semi.midiratio,\hold,h,\amp,amp,\seed,110+(b*16).asInteger]);
        add.(b,[\s_new,\tcFloor,-1,0,group,\out,bus+2,\hz,hz,\hold,h*0.93,\amp,0.72]);
    };
    vowel={ |b,pos,rate,len,amp,send|
        add.(b,[\s_new,\tcVowel,-1,0,group,\out,bus+4,\send,bus+6,\buf,vocal,
            \pos,pos,\rate,rate,\hold,len*beat,\amp,amp,\throw,send]);
    };
    edit={ |b,params| add.(b,[\n_set,master]++params) };
    hit={ |b,kind,amp,rate,hold,pan=0,highpass=30,lowpass=6500,send=0.1|
        add.(b,[\s_new,\tcGrooveDrum,-1,0,group,\out,bus+8,\send,bus+6,
            \buf,drums[kind],\amp,amp,\rate,rate,\hold,hold,\pan,pan,
            \highpass,highpass,\lowpass,lowpass,\throw,send]);
    };
    rows.add([0,[\s_new,\tcWarmPrint,master,1,group,\in,bus,\tape,tape]]);
    vowel.(0,0.75,1,0.62,0.75,0.09);
    motif = [
        [0.75,1.56,0,1.06,1.40,0.73],
        [2.75,0.45,1,2.13,1.17,0.21],
        [3.5,0.27,0,1.45,1.36,0.21],
        [4,1.8,0,1.08,1.44,0.91],
        [6.5,0.63,1,2.17,1.34,0.21],
        [7.48,0.33,0,1.5,1.42,0.21],
        [8,2.80,0,1.25,1.64,3.98],
        [12,0.83,1,2.21,1.20,0.21],
        [13,0.57,0,1.12,1.37,0.21],
        [15.25,0.47,0,1.52,1.30,0.21]
    ];
    4.do { |section|
        var offset=section*16;
        motif.do { |note|
            // Bars 9–10 open up around the accumulated feedback.
            if((section!=2) or: {note[0]>=8 and: {note[0]<15}}) {
                riff.(offset+note[0],note[1],note[2],note[3],note[4],note[5]);
            };
        };
        if(section!=2) {vowel.(offset+5.73,6.20,0.73,0.24,2.05,0.20)};
        vowel.(offset+10.30,7.63,1,0.28,3.85,0.65);
    };
    16.do { |bar|
        var offset=bar*4, kickBeats, throw=[0.06,0.10,0.12,0.08][bar.div(4)];
        if([8,9].includes(bar)) {
            hit.(offset,0,0.50,0.94,0.55,0,25,3200,0);
        } {
            kickBeats = if(bar.even) {[0,2.75]} {[0,1.5,3.5]};
            kickBeats.do { |b,i|
                hit.(offset+b,0,[0.90,0.75,0.68][i],0.94,0.55,0,25,3200,0);
            };
            // A slightly late snare on beat three gives the slow half-time weight.
            hit.(offset+2.045,1,0.67,0.82,0.70,-0.05,110,6500,throw);
            if(bar>=2) {
                [0,1,2,3].do { |b,i|
                    hit.(offset+b+0.025,2,[0.095,0.065,0.08,0.06][i],
                        0.86,0.15,0.22,850,5400,0.035);
                };
            };
        };
    };
    [7,15].do { |bar|
        hit.(bar*4+2.75,3,0.45,0.78,0.52,-0.2,60,3800,0.23);
        hit.(bar*4+3.25,3,0.56,0.68,0.58,0.18,60,3800,0.26);
    };

    // Feedback and damping evolve while delay pitch stays steady.
    [
        [12,0.82,1150,0.38], [16,0.84,1250,0.42],
        [24,0.88,1400,0.46], [31,0.84,1150,0.42],
        [32,0.88,1200,0.48], [38,0.82,900,0.38],
        [40,0.84,1100,0.42], [47.4,0.78,1000,0.34],
        [56,0.86,1250,0.42], [60,0.88,1350,0.46],
        [64,0.45,800,0.38]
    ].do { |row|
        edit.(row[0],[\fb,row[1],\color,row[2],\wet,row[3]]);
    };
    edit.(45.66,[\t_splice,1,\tapeMix,1]);
    edit.(46.30,[\level,0]);
    edit.(47.4,[\tapeMix,0]);
    edit.(48,[\level,1]);
    edit.(66,[\fade,0]);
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
                bus=Bus.audio(server,10);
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
