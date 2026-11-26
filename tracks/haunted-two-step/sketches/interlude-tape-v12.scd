// Native-rate stereo tape edits of this song's accepted printed music.
(
var output="HTS_TAPE12_OSC".getenv,dir="HTS_TAPE12_DIR".getenv;
var cues="HTS_TAPE12_CUES".getenv,seconds="HTS_TAPE12_SECONDS".getenv.asFloat;
var rows=List.new,defs,score,clips,setup=0.1,finish;
try {
if(output.isNil or: {dir.isNil or: {cues.isNil}}) {Error("Use render-interlude-tape-v12.py").throw};
clips=thisProcess.interpreter.executeFile(cues);
finish=setup+seconds+0.04;
defs=[
    SynthDef(\htsTapeBedV12,{
        OffsetOut.ar(0,PlayBuf.ar(2,0,BufRateScale.kr(0)));
        OffsetOut.ar(2,PlayBuf.ar(2,1,BufRateScale.kr(1)));
    }),
    SynthDef(\htsTapeImageV12,{ |buf=2,rate=1,startFrame=0,hold=1,attack=0.06,release=0.08|
        var x=PlayBuf.ar(2,buf,BufRateScale.kr(buf)*rate,1,startFrame);
        var shape=EnvGen.ar(Env.linen(attack,hold-attack-release,release,1,\sine),doneAction:2);
        OffsetOut.ar(4,x*shape);
    })
];
defs.do { |d| rows.add([0,[\d_recv,d.asBytes]]) };
["reference","bed","dub-entrance-music","development-music","warp-entrance-music"].do { |name,i|
    rows.add([0,[\b_allocRead,i,dir+/+(name++".wav")]])
};
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsTapeBedV12,2000,0,1000]]);
clips.do { |s,i|
    rows.add([setup+s[0],[\s_new,\htsTapeImageV12,2100+i,1,1000,
        \buf,s[1],\rate,s[2],\startFrame,s[3],\hold,s[4],\attack,s[5],\release,s[6]]]);
};
rows.add([setup+seconds+0.01,[\n_free,1000]]);
5.do { |i| rows.add([setup+seconds+0.02,[\b_free,i]]) };
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
["HTS_TAPE_V12_EXPORTED","images",clips.size,"setup",setup,"seconds",seconds].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
