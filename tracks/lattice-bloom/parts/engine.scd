// One musical mapping for live Orca packets and compiled Orca traces.
(
var directory = thisProcess.nowExecutingPath.dirname;
var shared = directory +/+ "../../../instruments";
(shared +/+ "electronic-voice-am.scd").load;
(shared +/+ "round-bass.scd").load;
(shared +/+ "synthetic-drums.scd").load;
(directory +/+ "fm-six-operators.scd").load;
~lbAlgorithm=0;
~lbModulationIndex=0.9;

~lbDefinitions = [\swhElectronicNote, \swhRoundBass, \swhCircuitKick,
    \swhCircuitSnare, \swhCircuitHat, \swhCircuitGhost, \swhCircuitZap]
    .collect { |name| SynthDescLib.global.at(name).def } ++ [
    ~lbFM6Definition,
    SynthDef(\lbToneChannel, { |in=0, out=0, gain=0.62, pan=0, send=0.34|
        var raw=In.ar(in,2);
        var signal=Balance2.ar(raw[0],raw[1],pan)*gain;
        Out.ar(out,signal);
        Out.ar(out+2,signal*send);
    }),
    SynthDef(\lbChord, { |out=0, freq=220, hold=1.5, amp=0.04, pan=0|
        var env=EnvGen.kr(Env([0,1,0.65,0],[0.13,hold,2.1],[-3,0,-4]),doneAction:2);
        var wave=(VarSaw.ar(freq*[0.998,1.002],0,[0.32,0.43]).sum*0.15)
            + (SinOsc.ar(freq)*0.75);
        var sound=LPF.ar(wave,1600+(env*1800))*env*amp;
        var stereo=Pan2.ar(sound,pan);
        Out.ar(out,stereo);
        Out.ar(out+2,stereo*0.5);
    }),
    SynthDef(\lbSpace, { |in=0, out=0, beat=0.51724138, gate=1, amp=1, roomMix=0.36|
        var dry=In.ar(in,2), source=LPF.ar(HPF.ar(In.ar(in+2,2),210),5400);
        var time=Lag.kr(beat,0.2)*[0.75,1.25];
        var echo=LPF.ar(CombC.ar(source.reverse,1.5,time,[3.2,4.1]),3600)*0.26;
        var room=JPverb.ar(source+(echo*0.25),3.5,0.5,1.3,
            modDepth:0.12,modFreq:0.16,low:0.35,high:0.55);
        var signal=LeakDC.ar(HPF.ar(dry+echo+(room*Lag.kr(roomMix,0.3)),28));
        var fade=EnvGen.kr(Env.asr(0.02,1,5.8,-4),gate);
        Out.ar(out,Limiter.ar(signal*amp,0.92,0.01)*fade);
    })
];

~lbStyle = { |bar|
    case {bar<8}{\intro} {bar<16}{\groove} {bar<24}{\variation} {bar<32}{\breakdown}
        {bar<48}{\fracture} {bar<56}{\return} {true}{\coda}
};

// Each entry is [offset seconds, server command]. Orca supplies all trigger
// times; offsets are a small swing or a short subdivision of the same trigger.
~lbCommands = { |path,args,frame,bus,group,ids,allocate,beatSeconds=0.51724138|
    var commands=List.new, bar=frame.div(16)%64, step=frame%16;
    var style=~lbStyle.(bar), phrase=bar.div(4)%4;
    var roots=[38,34,33,33,36,43,39,33], root=roots[bar.div(2)%8];
    var scale=[0,2,3,5,7,9,10], motif=[0,2,4,6,3,1,4];
    var voicings=[[62,65,69,72,76],[62,64,65,69,70],
        [60,64,65,69,72],[61,67,70,74,76],
        [62,65,69,72,76],[59,64,65,69,76],
        [63,67,70,74,81],[61,67,70,73,76]];
    var hookSteps=[0,3,6,8,11,14,16,22];
    var hookNotes=[74,69,72,77,76,74,69,72];
    var hinge=[4,7,12,15,18,23,26,31,36,39,42,47,52,55,58,63].includes(bar);
    var degree=args[0] ? 0, velocity=((args[1] ? 18)/35).clip(0,1);
    var swing=if(step.odd,beatSeconds*0.028,0);
    var intensity=case {style==\intro}{bar.linlin(0,7,0.30,0.78)}
        {style==\breakdown}{0.50} {style==\fracture}{0.95}
        {style==\coda}{bar.linlin(56,63,0.85,0.15)} {true}{0.86};
    var add={ |delay,message| commands.add([delay,message]) };
    var note={ |name,values,delay=0|
        add.(delay,[\s_new,name,allocate.value,0,group]++values);
    };
    var dry=[\out,bus,\roomBus,bus+2];
    var pitch, hold, selected;
    var algorithm=(args[2] ? ~lbAlgorithm).clip(0,2);

    switch(path.asSymbol,
        '/a', {
            ~lbAlgorithm=degree.clip(0,2);
            ~lbModulationIndex=(args[1] ? 16).linlin(0,35,0.45,1.55);
        },
        '/t', {
            if(step==0) { add.(0,[\n_set,ids.space,\beat,beatSeconds,
                \roomMix,if(style==\breakdown,0.57,0.33)]) };
            // Unequal 5+3 / 3+5 phrases have an audible hinge. The short reply
            // uses subdivisions of this Orca pulse, never another clock.
            if(hinge and: {bar>=12} and: {bar<56} and: {step==14}) {
                [0,1,2].do { |index|
                    note.(\swhCircuitZap,dry++[\amp,0.13-(index*0.024),
                        \rate,[1,1.335,0.75][index],\hold,0.12,
                        \pan,[-0.55,0.25,0.65][index],\send,0.32],
                        index*beatSeconds/6);
                };
            };
        },
        '/k', {
            if((bar>=8) and: {style!=\breakdown} and: {bar<62}) {
                if((hinge.not or: {step<12}) and:
                    {(style!=\fracture) or: {bar%4!=3 or: {step<10}}}) {
                    note.(\swhCircuitKick,dry++[\amp,0.58*intensity,
                        \shade,if(step==0,0.97,1.02),\send,0.055],swing);
                };
            };
        },
        '/s', {
            if((bar>=8) and: {bar<61} and: {style!=\breakdown}) {
                note.(\swhCircuitSnare,dry++[\amp,0.40*intensity,
                    \hold,0.25,\pan,-0.12,\send,0.24],swing);
                if((style==\fracture) and: {bar%4==3} and: {step==12}) {
                    [0.5,0.75].do { |part,index|
                        note.(\swhCircuitSnare,dry++[\amp,[0.095,0.065][index],
                            \hold,0.07,\rate,1+(index*0.07),\send,0.12],
                            swing+(part*beatSeconds/4));
                    };
                };
            };
        },
        '/h', {
            if((bar<62) and: {hinge.not or: {step<14}} and:
                {(style!=\breakdown) or: {step%4==2}}) {
                note.(\swhCircuitHat,dry++[\amp,(0.14+(degree*0.012))*intensity,
                    \hold,if(degree==4,0.13,0.042+(degree*0.009)),
                    \pan,if(degree.even,0.33,-0.25),\shade,0.94+(degree*0.03),
                    \send,0.12],swing);
            };
        },
        '/b', {
            if((bar>=4) and: {bar<61} and: {style!=\breakdown or: {step<8}}) {
                pitch=root+[0,0,7,0,12,0,10,7].wrapAt(degree);
                add.(swing,[\n_set,ids.bass,\freq,pitch.midicps,
                    \velocity,0.72+(velocity*0.22),\decay,
                    if(style==\fracture,0.44,0.76),\t_hit,1]);
            };
        },
        '/m', {
            if((bar>=2) and: {bar<63} and: {style!=\intro or: {step%4==0}}) {
                selected=hookSteps.indexOf(frame%32) ? (degree%8);
                // Orca's mutable ring supplies the degree; folded upper
                // degrees preserve the low A/C answer in the original cell.
                pitch=74+scale.wrapAt(degree)-if((degree%7)>=4,12,0);
                if(style==\breakdown) { pitch=pitch+12 };
                if(style==\return and: {selected==7}) {pitch=76};
                hold=beatSeconds*if(selected==7,1.5,0.42+(selected%3*0.11));
                note.(\lbSixFM,[\out,bus+4,\freq,pitch.midicps,
                    \hold,hold,\velocity,if([0,3].includes(selected),0.85,0.72)*intensity*(velocity/0.55),
                    \color,0.15,\algorithm,algorithm,\index,~lbModulationIndex],swing);
                if((style==\fracture or: {style==\return}) and:
                    {bar%4==3} and: {selected==7}) {
                    [79,81,77].do { |midi,index|
                        note.(\lbSixFM,[\out,bus+6,\freq,midi.midicps,
                            \hold,0.055,\velocity,0.32-(index*0.04),\color,0.45,
                            \algorithm,2,\index,1.2],
                            swing+((index+1)*beatSeconds/6));
                    };
                };
            };
        },
        '/x', {
            if((bar>=12) and: {bar<60} and: {style!=\breakdown}) {
                if((style==\fracture) or: {step%4!=0}) {
                    note.(\swhCircuitGhost,dry++[\amp,0.13*intensity,
                        \shade,[0.8,1.2,1.6,0.95,1.35].wrapAt(degree),
                        \pan,degree.linlin(0,4,-0.65,0.65),\send,0.45],swing);
                    if(style==\fracture and: {degree%3==0}) {
                        note.(\lbSixFM,[\out,bus+6,
                            \freq,(86+scale.wrapAt(degree)).midicps,
                            \hold,0.045,\velocity,0.22,\color,0.7,
                            \algorithm,2,\index,1.35],swing);
                    };
                };
            };
        },
        '/c', {
            if(bar<63) {
                selected=voicings[bar.div(2)%8];
                if(style==\breakdown and: {bar>=28}) {
                    selected=[63,67,70,74,81]; // Ebmaj7(#11), a contrasting arrival.
                };
                selected.do { |midi,index|
                    note.(\lbChord,[\out,bus,\freq,midi.midicps,
                        \hold,beatSeconds*if(style==\breakdown,5.3,2.7),
                        \amp,0.039*intensity,\pan,index.linlin(0,4,-0.58,0.58)],
                        index*0.009);
                };
            };
        }
    );
    commands.asArray
};
)
