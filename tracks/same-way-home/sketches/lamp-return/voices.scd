// Continuous spatial focus brings the same sources close for the encounter.
(
~swiFocusDefinitions = [
    SynthDef(\swiToneSpace, { |in = 0, sidechain = 2, out = 0,
        wet = 0.7, echo = 0.22, focus = 0|
        var near = Lag.kr(focus.clip(0,1), 2.4);
        var source = LPF.ar(HPF.ar(In.ar(in,2),180),6200);
        var chorus = DelayC.ar(source.reverse,0.06,
            SinOsc.kr([0.12,0.16],[0,pi]).range(0.019,0.031));
        var repeats = LPF.ar(CombC.ar(source.reverse,1,
            (60/156)*[0.75,1.5],3.8 - (near*2.4)),4100);
        var room = JPverb.ar(DelayC.ar(source+(chorus*0.3),0.06,0.024),
            8.5 - (near*6.8),0.4,1.8 - (near*0.8),modDepth:0.18,modFreq:0.22);
        var wash = LPF.ar(HPF.ar(room,250),5700);
        var signal = (wash*wet*(1-(near*0.62)))
            + (repeats*echo*(1-(near*0.76))) + (chorus*0.14)
            + (source*near*0.22);
        var center = Mix(signal)*0.5;
        var sides = (signal[0]-signal[1])*0.5*(0.98-(near*0.72));
        var activity = Amplitude.kr(Mix(HPF.ar(In.ar(sidechain,2),300))*0.5,0.02,0.3);
        var duck = LagUD.kr((1/(1+(activity*2.5))).clip(0.72,1),0.025,0.5);
        Out.ar(out,[center+sides,center-sides]*duck);
    }),
    SynthDef(\swiVocalSpace, { |in = 0, out = 0, wet = 0.72, focus = 0|
        var near = Lag.kr(focus.clip(0,1),2.4);
        var source = LPF.ar(HPF.ar((In.ar(in,2)*1.5).tanh/1.5,180),4700);
        var doubles = DelayC.ar(source.reverse,0.06,[0.024,0.033]);
        var repeats = LPF.ar(CombC.ar(source.reverse,1,
            (60/156)*[0.75,1.5],5 - (near*3.7)),2800);
        var room = JPverb.ar(DelayC.ar(source+(doubles*0.25),0.06,0.025),
            9-(near*7.5),0.5,1.8-(near*0.7),modDepth:0.16,modFreq:0.21);
        var signal = (source*(0.30+(near*0.32)))
            + (doubles*0.15) + (repeats*wet*0.3*(1-(near*0.72)))
            + (LPF.ar(HPF.ar(room,280),4300)*wet*(1-(near*0.64)));
        var center = Mix(signal)*0.5;
        var sides = (signal[0]-signal[1])*0.5*(1-(near*0.7));
        Out.ar(out,[center+sides,center-sides]);
    }),
    SynthDef(\swiMaster, { |in = 0, out = 0, gain = 1, gate = 1,
        release = 10, focus = 0|
        var raw = HPF.ar(LeakDC.ar(In.ar(in,2)),25);
        var center = Mix(raw)*0.5;
        var sides = HPF.ar((raw[0]-raw[1])*0.5,150)
            * (1-(Lag.kr(focus,2.4)*0.75));
        var signal = [center+sides,center-sides];
        var control = Amplitude.ar(Mix(signal)*0.5,0.01,0.15);
        var envelope = EnvGen.kr(Env.asr(0.012,1,release,-4),gate,doneAction:2);
        signal = Compander.ar(signal,control,0.38,1,0.86,0.012,0.18);
        signal = Limiter.ar(signal*gain,0.89,0.01)*envelope;
        Out.ar(out,Balance2.ar(signal[0],signal[1],0));
    })
];
)
