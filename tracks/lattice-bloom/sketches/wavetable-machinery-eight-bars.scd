// KOL-26: bounded offline audition of source bars 9–16. This file exports
// a score; it does not install experimental voices into the live receiver.
// LB_WT_MODE=mix (default), dry (same voices without new FX), or solo.
(
var directory=thisProcess.nowExecutingPath.dirname;
var tracePath="LB_TRACE".getenv,oscPath="LB_SCORE_OSC".getenv;
var mode=("LB_WT_MODE".getenv ? "mix").asSymbol;
var rows=List.new,serial=1100,ids=(bass:1001,lead:1002,glint:1003,space:1004);
var bus=16,group=1000,beatSeconds=60/116,duration=32*beatSeconds;
var append={ |time,message| rows.add([time,message]) };
var allocate={serial=serial+1;serial},score;
if(tracePath.isNil or: {oscPath.isNil}) {Error("LB_TRACE and LB_SCORE_OSC are required").throw};
if([\mix,\dry,\solo].includes(mode).not) {Error("Unknown LB_WT_MODE").throw};
(directory +/+ "wavetable-machinery-engine.scd").load;
~lbDefinitions.do { |def| append.(0,[\d_recv,def.asBytes]) };
~lbWTBufferMessages.do { |msg| append.(0,msg) };
append.(0.02,[\g_new,group,0,0]);
[
    [\s_new,\lbWTBass,ids.bass,1,group,\out,bus],
    [\s_new,\lbWTFX,ids.lead,1,group,\in,bus+4,\throwIn,bus+8,
        \out,bus,\beat,beatSeconds,\echoLevel,if(mode==\dry,0,0.34)],
    [\s_new,\lbToneChannel,ids.glint,1,group,\in,bus+6,\out,bus,\gain,0.37],
    [\s_new,\lbSpace,ids.space,1,group,\in,bus,\beat,beatSeconds]
].do { |msg| append.(0.04,msg) };
File.readAllString(tracePath).split(Char.nl).do { |line|
    if(line.size>0) {
        var fields=line.split(Char.tab),frame=fields[0].asInteger,path=fields[1];
        if(frame>=128 and: {frame<256}) {
            if(mode!=\solo or: {['/t','/a','/m','/b'].includes(path.asSymbol)}) {
                ~lbCommands.(path,fields.copyRange(2,fields.size-1).collect(_.asInteger),
                    frame,bus,group,ids,allocate,beatSeconds).do { |entry|
                    append.(0.1+((frame-128)*beatSeconds/4)+entry[0],entry[1]);
                };
            };
        };
    };
};
append.(0.1+duration,[\n_set,ids.bass,\amp,0]);
append.(0.1+duration,[\n_set,ids.space,\gate,0]);
append.(0.1+duration+6.1,[\n_free,group]);
12.do { |index| append.(0.11+duration+6.1,[\b_free,index]) };
append.(0.12+duration+6.1,[0]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(oscPath,TempoClock.new(1));
["LB_WT_EXPORTED",mode,oscPath,score.endTime].postln;
0.exit;
)
