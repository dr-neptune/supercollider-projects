// HTS_COMPACT_OSC + HTS_COMPACT_DIR containing core/shaker/music.wav.
// V14: level automation only. Retained voices/loops/FX/rate clock from V9.
// Every bus is local to this offline score. Source loop starts80ms before beat1.
(
var output="HTS_COMPACT_OSC".getenv,sourceDir="HTS_COMPACT_DIR".getenv;
var cuePath="HTS_COMPACT_CUES".getenv,trace="HTS_COMPACT_TRACE".getenv;
var beat=60/132,lead=0.35,seconds=lead+(384*beat)+10.24;
var rows=List.new,definition,score,cues,setup=0.1,finish=setup+seconds+0.04;
try {
if(output.isNil or: {sourceDir.isNil or: {cuePath.isNil}}) {
    Error("Use render-compact-song-v9.py, or set HTS_COMPACT_OSC/DIR/CUES").throw;
};
cues=thisProcess.interpreter.executeFile(cuePath);
definition=SynthDef(\htsCompactLevelsV14,{ |out=0,seconds=185.1354545,
    coreLevel=0,shakerLevel=0,musicLevel=0.65,coreRate=1,cutoff=14000,
    warp=0,pitchSemitones=0,magic=0.14,fxLevel=1,pitchBend=0|
    var core,shaker,music,drums,local,feed,feedD,m,feedback,pitch,ratio,tracking;
    var primaryIn,secondaryIn,primary,secondary,a,b,echo,room,rainbow,activity,duck;
    var corePhase,shakerPhase,loopStart,gate,shifted,wetFade,endFade,direct,kit;
    RandID.ir(1);RandSeed.ir(1,64192);
    // Delay clocks start with the source80ms before the nominal first downbeat.
    loopStart=Impulse.ar(0);
    corePhase=Phasor.ar(loopStart,BufRateScale.kr(0)*coreRate,0,BufFrames.kr(0));
    shakerPhase=Phasor.ar(loopStart,BufRateScale.kr(1),0,BufFrames.kr(1));
    core=BufRd.ar(2,0,corePhase,1,4)*Lag.kr(coreLevel,0.18);
    shaker=BufRd.ar(2,1,shakerPhase,1,4)*Lag.kr(shakerLevel,0.22);
    drums=LPF.ar(core+shaker,Lag.kr(cutoff,0.04));
    music=PlayBuf.ar(2,2,BufRateScale.kr(2),1,0)*Lag.kr(musicLevel,0.30);
    shifted=PitchShift.ar(music,0.16,Lag.kr(pitchSemitones,0.25).midiratio,0.003,0.018);
    music=XFade2.ar(music,shifted,(Lag.kr(warp,0.025)*2)-1);
    music=LPF.ar(music,Lag.kr(warp,0.04).linexp(0,1,14000,650));
    feed=LPF.ar(HPF.ar(music,220),3200);feedD=LPF.ar(HPF.ar(drums,550),4200);
    m=Lag.kr(magic,0.12);feedback=0.55+(m*0.32);
    pitch=0.04+(m*0.14)+SinOsc.kr(0.11).range(-0.025,0.025)+Lag.kr(pitchBend,0.12);
    ratio=pitch.midiratio;
    tracking=(SinOsc.kr([0.073,0.091],[0,1.7]).range(0.104,0.1933333)
        +(m*0.0733333))*(120/132);
    local=LocalIn.ar(4);
    primaryIn=(feed*0.42)+(local.copyRange(0,1)*feedback)
        +(local.copyRange(2,3).reverse*(0.08+(m*0.12)));
    secondaryIn=(feed.reverse*0.12)+(local.copyRange(0,1).reverse*0.45)
        +(local.copyRange(2,3)*feedback*0.48);
    primary=DelayC.ar(PitchShift.ar(primaryIn,0.085,ratio,0.007,0.014),0.65,tracking);
    secondary=DelayC.ar(PitchShift.ar(secondaryIn,0.12,ratio*2,0.004,0.02),0.7,
        ([0.375,0.625]+SinOsc.kr([0.13,0.17]).range(-0.004,0.004))*(120/132));
    a=LPF.ar(HPF.ar(LeakDC.ar((primary*2).tanh/2),240),3100);
    b=LPF.ar(HPF.ar(LeakDC.ar((secondary*2.4).tanh/2.4),330),3000);
    echo=LPF.ar(HPF.ar(CombC.ar(feed.reverse,0.7,[beat*0.75,beat*1.25],1.4),320),3100);
    room=JPverb.ar(DelayC.ar((feed*0.35)+(feedD*0.04)+(a*0.20)+(b*0.35),0.1,0.024),
        3.1,0.73,1.8,modDepth:0.13,modFreq:0.17,low:0.16,high:0.30);
    room=LPF.ar(HPF.ar(room,380),3000);
    activity=Amplitude.kr(drums[0].abs.max(drums[1].abs),0.003,0.12);
    duck=(0.055/(activity+0.04)).clip(0.55,1);
    wetFade=EnvGen.kr(Env([0,1,1,0,0],[0.025,seconds-0.825,0.6,0.2],[0,0,-4,0]));
    LocalOut.ar((a++b)*wetFade);
    // V8's actual return calibration and combined bus trim, kept for normal sections.
    room=LeakDC.ar(room)*duck*wetFade*Lag.kr(fxLevel,0.30)*(-2.773843958177741).dbamp;
    rainbow=LeakDC.ar((a*0.95)+(b*0.35)+(echo*0.15))*duck*wetFade
        *Lag.kr(fxLevel,0.30)*(-4.138016449787566).dbamp;
    direct=music*(-1.0380912334481305).dbamp;
    room=room*(-1.0380912334481305).dbamp;
    rainbow=rainbow*(-1.0380912334481305).dbamp;
    endFade=EnvGen.kr(Env([1,1,0,0],[seconds-0.8,0.6,0.2],[0,-4,0]));
    Out.ar(out,(drums+direct+room+rainbow)*endFade);
    Out.ar(out+2,drums*endFade);
    Out.ar(out+4,direct*endFade);
    Out.ar(out+6,room*endFade);
    Out.ar(out+8,rainbow*endFade);
    Out.ar(out+10,shaker*endFade);
    Out.ar(out+12,core*endFade);
});
rows.add([0,[\d_recv,definition.asBytes]]);
["core","shaker","music"].do { |name,i| rows.add([0,[\b_allocRead,i,sourceDir+/+(name++".wav")]]) };
rows.add([0.02,[\g_new,1000,0,0]]);
// Source files are shifted by the same80ms prefix: all nodes share one clock.
rows.add([setup+lead-0.08,[\s_new,\htsCompactLevelsV14,2000,0,1000,
    \seconds,seconds-(lead-0.08)]]);
cues.do { |cue| rows.add([setup+cue[0],[\n_set,2000]++cue.copyToEnd(1)]) };
rows.add([setup+seconds+0.01,[\n_free,1000]]);
3.do { |i| rows.add([setup+seconds+0.02,[\b_free,i]]) };
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
if(trace.notNil) {File.use(trace,"w",{ |f| f.write("source_seconds\tcontrols\n");
    cues.do { |cue| f.write(cue.asString++"\n") } })};
["HTS_COMPACT_LEVELS_V14_EXPORTED","bars",96,"bpm",132,"sourceSeconds",seconds,
    "setup",setup,"finish",finish,"cues",cues.size].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
