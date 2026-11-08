// KOL-26. Offline listening alternative; main score/voices remain independent.
// Handcrafted harmonic tables, single-oscillator lead, and a gated bass.
(
var directory=thisProcess.nowExecutingPath.dirname;
var original,set,leadDefinition,bassDefinition,effectsDefinition;
(directory +/+ "dark-physical-eight-bars.scd").load;
original=~lbCommands;
set={ |message,key,value|
    var index=message.indexOf(key);
    if(index.notNil) {message[index+1]=value} {message=message++[key,value]};
    message
};

// Eight adjacent lead tables and four bass tables. b_gen flag 7 normalizes,
// clears and writes SuperCollider's interpolating wavetable representation.
// At the highest hook pitch, the highest table partial stays below Nyquist.
~lbWTHarmonics=[
    [1,0.04,0.52,0.02,0.27,0,0.13,0.03,0.07,0,0.04,0,0.02,0,0.01,0],
    [1,0.44,0.17,0.26,0.05,0.16,0.08,0.03,0.10,0,0.04,0.02,0,0.01,0,0],
    [1,-0.22,0.56,0.08,-0.31,0.03,0.19,0.02,-0.12,0,0.06,0,-0.03,0,0,0],
    [0.72,0.08,0.12,0.41,0.66,0.38,0.07,0.04,0.21,0.29,0.12,0,0.04,0,0,0],
    [0.82,0.31,-0.26,0.07,0.51,-0.08,0.17,0.25,-0.05,0.16,0,0.07,0.03,0,0,0],
    [0.65,0.07,0.47,0.08,0.12,0.39,0.62,0.33,0.09,0.06,0.15,0.12,0.03,0,0,0],
    [1,0.24,0.08,-0.29,0.16,0.04,-0.17,0.12,0.03,-0.07,0.04,0.02,0,0,0,0],
    [1,0.05,0.40,0.02,0.18,0,0.08,0.02,0.04,0,0.02,0,0,0,0,0],
    [1,0.20,0.32,0.06,0.14,0.03,0.07,0.02,0.04,0.01,0.02,0.01],
    [1,-0.12,0.42,0.10,-0.20,0.04,0.10,0.02,-0.05,0.01,0.02,0],
    [1,0.35,0.18,-0.13,0.16,0.06,-0.07,0.04,0.03,0.02,0.01,0],
    [1,0.10,0.28,0.04,0.12,0.02,0.06,0.01,0.03,0,0.01,0]
];
~lbWTBufferMessages=~lbWTHarmonics.collect { |partials,index|
    [\b_alloc,index,2048,1,([\b_gen,index,\sine1,7]++partials).asRawOSC]
};

leadDefinition=SynthDef(\lbWTLead, { |out=0,throwOut=0,table=0,freq=440,
    hold=0.24,velocity=0.7,position=0.6,drive=1.7,throw=0.1|
    var envelope=EnvGen.ar(Env([0,1,0.68,0.68,0],
        [0.003,0.045,hold.max(0.06),0.12],[-2,-3,0,-5]),doneAction:2);
    var scan=EnvGen.kr(Env([1.15,0,0.32],[0.065,hold+0.12],[-4,1]));
    var wave=VOsc.ar(table+(position+scan).clip(0,6.98),freq);
    var folded=(wave*drive).fold2(0.82);
    var edge=HPF.ar(folded,650)*0.24;
    // A fixed notch and small parallel fold replace the old FM bell contour.
    var body=BRF.ar(wave+(edge*0.75),1750,0.45);
    var sound=LPF.ar(LeakDC.ar(body),6200)*envelope
        *velocity.clip(0,1.3).pow(1.15)*0.30;
    var stereo=Pan2.ar(sound,-0.13);
    Out.ar(out,stereo);
    Out.ar(throwOut,stereo*throw);
});

bassDefinition=SynthDef(\lbWTBass, { |out=0,table=8,freq=55,amp=0,
    velocity=1,t_hit=0,decay=0.28,position=0.3|
    // Stable oscillator pitch: no portamento, pitch envelope or filter pluck.
    // Flat middle of each gate and a short release remove the round bubble.
    var envelope=EnvGen.ar(Env([0,1,0.87,0.87,0],
        [0.009,0.018,(decay-0.075).max(0.02),0.048],[-2,-2,0,-5]),t_hit);
    var wave=VOsc.ar(table+position.clip(0,2.98),freq);
    var grit=LPF.ar(HPF.ar((wave*3.1).tanh,160),1250)*0.31;
    var sub=SinOsc.ar(freq)*0.72;
    var low=LPF.ar(wave,210)*0.24;
    var signal=LeakDC.ar(sub+low+grit)*envelope*amp*velocity.clip(0,1.2)*0.67;
    Out.ar(out,Pan2.ar(signal,0));
});

effectsDefinition=SynthDef(\lbWTFX, { |in=0,throwIn=0,out=0,beat=0.51724138,
    gain=0.88,send=0.07,echoLevel=0.34,metal=0.19|
    var dry=In.ar(in,2)*gain;
    var source=LPF.ar(HPF.ar(In.ar(throwIn,2),380),4200);
    var echo=CombC.ar(source.reverse,1.5,beat*[0.75,1.25],[0.83,1.13]);
    var shifted=FreqShift.ar(echo,[37,-53]);
    var shell=AllpassC.ar(shifted,0.04,[0.0113,0.0179],0.09);
    var return=LPF.ar(HPF.ar(echo+(shell*metal),480),3700)*echoLevel;
    Out.ar(out,dry+return);
    Out.ar(out+2,(dry*send)+(return*0.08));
});
~lbDefinitions=~lbDefinitions.reject { |def|
    [\swhRoundBass,\lbSixFM].includes(def.name)
}++[leadDefinition,bassDefinition,effectsDefinition];

~lbCommands={ |path,args,frame,bus,group,ids,allocate,beatSeconds=0.51724138|
    var messages=original.(path,args,frame,bus,group,ids,allocate,beatSeconds);
    var phase=frame%32,scene=(args[2] ? ~lbAlgorithm).clip(0,2);
    if(path.asSymbol=='/m') {
        messages=messages.collect { |entry|
            var old=entry[1],get={ |key| old[old.indexOf(key)+1] };
            [entry[0],[\s_new,\lbWTLead,old[2],old[3],old[4],
                \out,bus+4,\throwOut,bus+8,\freq,get.(\freq),
                \hold,get.(\hold)*0.78,\velocity,get.(\velocity),
                \position,[0.35,2.15,4.7][scene],
                \drive,~lbModulationIndex.linlin(0.45,1.55,1.25,2.6),
                \throw,if(phase==22,0.92,if(phase==14,0.44,0.08))]]
        };
    };
    if(path.asSymbol=='/b') {
        messages=messages.collect { |entry|
            var msg=entry[1].copy;
            msg=set.(msg,\amp,0.43);
            msg=set.(msg,\position,[0.2,0.85,1.7,0.65][frame.div(32)%4]);
            [entry[0],msg]
        };
    };
    messages
};
)
