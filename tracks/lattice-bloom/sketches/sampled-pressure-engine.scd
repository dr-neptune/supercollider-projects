// KOL-27: sample-based drum pressure over the unchanged wavetable hook.
// This is an offline listening alternative, not the main/live arrangement.
(
var directory=thisProcess.nowExecutingPath.dirname;
var original,sliceDefinition,drumChannelDefinition,chordDefinition;
(directory +/+ "wavetable-machinery-engine.scd").load;
original=~lbCommands;
~lbPressureTexture=("LB_PRESSURE_MODE".getenv ? "both")=="both";
~lbPressureSamplePaths=["break-164-fitted-160.wav","break-128-fitted-160.wav"]
    .collect { |name| (directory +/+ "../samples/breaks" +/+ name).standardizePath };
~lbPressureSlices=[
    (kick:[0.0,1.492],snare:[0.372,0.925,1.866,2.431],hat:[0.174,0.725,1.104,2.604]),
    (kick:[0.0,1.695],snare:[0.376,0.925,1.870,2.432],hat:[0.736,1.109,2.063,2.610])
];

sliceDefinition=SynthDef(\lbPressureSlice, { |out=0,buf=32,position=0,rate=1,
    hold=0.1,amp=0.4,pan=0,highpass=100,lowpass=11000|
    var raw=PlayBuf.ar(2,buf,BufRateScale.kr(buf)*rate,1,
        position*BufSampleRate.kr(buf),loop:0);
    var envelope=EnvGen.ar(Env.linen(0.0007,(hold-0.0057).max(0.003),0.005),doneAction:2);
    var filtered=LPF.ar(HPF.ar(LeakDC.ar(raw),highpass),lowpass);
    Out.ar(out,Balance2.ar(filtered[0],filtered[1],pan)*envelope*amp);
});

drumChannelDefinition=SynthDef(\lbPressureDrumChannel, { |in=0,out=0|
    var raw=In.ar(in,2);
    var clipped=(raw*1.7).tanh/1.7;
    var scrape=HPF.ar((raw*4.2).tanh/4.2,1300)*0.16;
    var signal=LeakDC.ar(clipped+scrape);
    Out.ar(out,signal);
    Out.ar(out+2,HPF.ar(signal,1300)*0.035);
});

chordDefinition=SynthDef(\lbPressureChord, { |out=0,hold=0.32,amp=0.034,
    pan=0,tablePosition=3.2|
    var freqs=\freqs.kr([293.66,349.23,440,659.25]);
    var envelope=EnvGen.ar(Env([0,0.12,1,0.55,0],
        [0.035,0.115,hold,0.17],[2,2,-2,-5]),doneAction:2);
    var voices=VOsc.ar(tablePosition+SinOsc.kr([0.17,0.13,0.19,0.11],
        [0,1.2,2.3,3.7]).range(0,0.5),freqs*[0.999,1.001,0.9985,1.0005]);
    var grain=Latch.ar(voices,Impulse.ar([12000,11025,10000,13500]));
    var rubbed=(voices*0.65)+(grain*0.35);
    var stereo=Splay.ar(rubbed,0.65,levelComp:true);
    var shell=AllpassC.ar(stereo,0.04,[0.0067,0.0093],0.075)*0.25;
    var sound=LPF.ar(HPF.ar(stereo+shell,430),3900);
    var signal=Balance2.ar(sound[0],sound[1],pan)*envelope*amp;
    Out.ar(out,signal);
    Out.ar(out+2,signal*0.12);
});
~lbDefinitions=~lbDefinitions++[sliceDefinition,drumChannelDefinition,chordDefinition];

~lbCommands={ |path,args,frame,bus,group,ids,allocate,beatSeconds=0.51724138|
    var messages=original.(path,args,frame,bus,group,ids,allocate,beatSeconds);
    var bar=frame.div(16),step=frame%16,phase=frame%32,cycle=frame.div(32)%4;
    var bank=if(~lbAlgorithm==2,1,0),slices=~lbPressureSlices[bank];
    var swing=if(step.odd,beatSeconds*0.028,0);
    var add={ |offset,position,hold,amp,rate=1,pan=0,highpass=100,lowpass=11000|
        messages=messages.add([offset,[\s_new,\lbPressureSlice,allocate.value,0,group,
            \out,bus+10,\buf,32+bank,\position,position,\hold,hold,
            \amp,amp,\rate,rate,\pan,pan,\highpass,highpass,\lowpass,lowpass]]);
    };
    switch(path.asSymbol,
        '/k', {
            // Preserve the synthesized low-end anchor; add a dry sampled skin.
            add.(swing,slices.kick.wrapAt(cycle),0.13,0.34,0.90,0,95,6800);
        },
        '/s', {
            messages=[];
            add.(swing,slices.snare.wrapAt(bar+if(step==12,1,0)),0.205,
                if(step==12,0.70,0.62),[0.91,0.96,0.88,0.94][cycle],-0.07,115,9500);
        },
        '/h', {
            messages=[];
            add.(swing,slices.hat.wrapAt(frame.div(2)),
                if(args[0]==4,0.10,0.045),if(step%4==2,0.32,0.22),
                [1.04,0.97,1.09,0.94].wrapAt(args[0]),
                if(args[0].even,0.25,-0.25),3100,12500);
        },
        '/x', {
            messages=[];
            if(bar>=12 and: {step%4!=0}) {
                add.(swing,slices.snare.wrapAt(frame),0.042,0.20,
                    [1.17,0.79,1.03].wrapAt(args[0]),args[0].linlin(0,4,-0.4,0.4),700,6500);
            };
        },
        '/t', {
            // Brief 32nd/48th-note replies occupy the end of each two-bar cell.
            // Their only clock is this native Orca tick, not a parallel loop.
            if(phase==27) {
                [0,0.5].do { |part,index|
                    add.(part*beatSeconds/4,slices.snare.wrapAt(cycle+index),
                        0.045,[0.18,0.25][index],[1.12,0.86][index],
                        [-0.3,0.3][index],650,8000);
                };
            };
            if(phase==31) {
                var count=if(cycle.odd,3,2);
                count.do { |index|
                    add.(index*beatSeconds/(4*count),
                        slices.snare.wrapAt(cycle)+if(index==0,0.08,0),
                        0.035,[0.18,0.27,0.22][index],if(index==0,-0.85,0.90+(index*0.12)),
                        [-0.25,0.25,0][index],950,8500);
                };
            };
            if(~lbPressureTexture and: {[2,24].includes(phase)}) {
                var voicings=[[62,65,69,76],[59,64,65,69],[63,67,70,81],[61,67,70,76]];
                var pitches=voicings[cycle].midicps;
                // Raw Score messages need the same array-control encoding as
                // Synth.new; otherwise the nested frequencies become a blob.
                messages=messages.add([0,[\s_new,\lbPressureChord,allocate.value,0,group,
                    \out,bus,\freqs,pitches,\hold,if(phase==2,0.24,0.12),
                    \amp,if(phase==2,0.16,0.11),\pan,if(phase==2,-0.3,0.3),
                    \tablePosition,[2.4,3.5,4.7,1.7][cycle]].asOSCArgArray]);
            };
        }
    );
    messages
};
)
