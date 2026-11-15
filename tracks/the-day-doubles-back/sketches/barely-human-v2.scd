// Throat Current, barely-human listening sketch, pass 2.
// Shorter grains and less exposed voice, with the late vowel inside the riff.
// Evaluate the block for live playback.
// Set THROAT_SCORE_OSC to export the identical phrase for scsynth -N at 48 kHz.
(
var dir = thisProcess.nowExecutingPath.dirname, path, exportPath = "THROAT_SCORE_OSC".getenv;
var beat = 60/64, defs, phrase, lead = 0.10, end = 16.45;
path = dir.dirname +/+ "samples/reverbera-850916-mono.wav";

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
    SynthDef(\tcPrint, { |in, out=0, tape, level=1, tapeMix=0, t_splice=0, fb=0.62|
        var grains=In.ar(in,2), floor=In.ar(in+2,2), voice=In.ar(in+4,2);
        var send=In.ar(in+6,2), ret=LocalIn.ar(2), delays, fuzz, mix, head, origin, back;
        delays=DelayC.ar(send+(ret.reverse*fb),0.75,[0.3516,0.46875]);
        ret=LeakDC.ar(LPF.ar((HPF.ar(delays,160)*2.15).tanh*0.74,2850));
        LocalOut.ar(ret);
        fuzz=(HPF.ar(grains,52)*18 + floor[1]*8).tanh;
        fuzz=LPF.ar(HPF.ar((fuzz*1.55).tanh,72),3250)*0.49;
        mix=LeakDC.ar(fuzz + floor[0] + (voice*0.45) + (ret*0.54));
        head=Phasor.ar(0,1,0,BufFrames.kr(tape));
        BufWr.ar(mix,tape,head);
        origin=Latch.ar(head,T2A.ar(t_splice));
        back=BufRd.ar(2,tape,(origin-128-Sweep.ar(T2A.ar(t_splice),SampleRate.ir*0.89)).wrap(0,BufFrames.kr(tape)-1),1,4);
        Out.ar(out,Limiter.ar(XFade2.ar(mix,back,Lag.kr(tapeMix,0.009)*2-1)*Lag.kr(level,0.008)*0.86,0.91,0.005));
    })
];

// The recording passes from rough phonation around 1–3 s to an A vowel around 7.8 s.
// Times below are in beats; sample positions are in seconds.
phrase = { |group, bus, vocal, tape, master|
    var rows=List.new, add, riff, vowel, edit;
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
    rows.add([0,[\s_new,\tcPrint,master,1,group,\in,bus,\tape,tape]]);
    vowel.(0,0.75,1,0.62,0.75,0.09);
    riff.(0.75,1.56,0,1.06,1.40,0.73);
    riff.(2.75,0.45,1,2.13,1.17); riff.(3.5,0.27,0,1.45,1.36);
    riff.(4,1.8,0,1.08,1.44,0.91);
    vowel.(5.73,6.20,0.73,0.24,2.05,0.9);
    riff.(6.5,0.63,1,2.17,1.34); riff.(7.48,0.33,0,1.5,1.42);
    riff.(8,2.80,0,1.25,1.64,3.98);
    // The short original-register vowel emerges while the low riff still holds.
    vowel.(10.30,7.63,1,0.28,3.85,1.20);
    edit.(10.82,[\fb,0.87]);
    riff.(12,0.83,1,2.21,1.20);
    riff.(13,0.57,0,1.12,1.37);
    edit.(13.66,[\t_splice,1,\tapeMix,1]); edit.(14.30,[\level,0]);
    edit.(14.7,[\tapeMix,0,\fb,0.08]);
    edit.(15.25,[\level,1]); riff.(15.25,0.47,0,1.52,1.30);
    edit.(16.0,[\level,0]); rows.asArray.sortBy(0)
};

if(exportPath.notNil) {
    var rows=List.new;
    defs.do { |d| rows.add([0,[\d_recv,d.asBytes]]) };
    rows.add([0,[\b_allocRead,0,path]]); rows.add([0,[\b_alloc,1,144000,2]]);
    rows.add([0.01,[\g_new,2000,0,0]]);
    phrase.(2000,16,0,1,2001).do { |e| rows.add([e[0]+0.04,e[1]]) };
    rows.add([end-0.2,[\n_free,2000]]);
    rows.add([end-0.1,[\b_free,0]]); rows.add([end-0.08,[\b_free,1]]);
    rows.add([end,[0]]);
    Score.new.score_(rows.asArray).sort.write(exportPath,TempoClock.new(1));
    "THROAT_CURRENT_EXPORTED".postln; 0.exit;
} {
    // Own all playback resources so reevaluation retires only this take.
    if(~tcStop.notNil) { ~tcStop.value };
    s.waitForBoot {
        var task, group, bus, vocal, tape, cleaned=false, stop;
        stop={
            if(cleaned.not) {
                cleaned=true; if(task.notNil and: { task !== thisThread }) { task.stop };
                if(group.notNil) { group.free }; if(bus.notNil) { bus.free };
                if(vocal.notNil) { vocal.free }; if(tape.notNil) { tape.free };
                CmdPeriod.remove(stop);
            }
        };
        ~tcStop=stop; CmdPeriod.add(stop);
        task=Routine({
            var master, last=0;
            defs.do { |d| s.sendMsg(\d_recv,d.asBytes) };
            vocal=Buffer.read(s,path); tape=Buffer.alloc(s,(s.sampleRate*3).asInteger,2);
            bus=Bus.audio(s,8); group=Group.head(s); master=s.nextNodeID; s.sync;
            phrase.(group.nodeID,bus.index,vocal.bufnum,tape.bufnum,master).do { |e|
                (e[0]-last).wait; s.sendBundle(s.latency,e[1]); last=e[0];
            };
            (end-last+s.latency).wait; stop.value
        }).play(SystemClock);
    };
};
)
