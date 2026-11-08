// KOL-27: eight source bars at 116 BPM. LB_PRESSURE_MODE=drums or both.
// Export to LB_SCORE_OSC from the compiled Orca trace at LB_TRACE.
(
var directory=thisProcess.nowExecutingPath.dirname;
var tracePath="LB_TRACE".getenv,oscPath="LB_SCORE_OSC".getenv;
var mode=("LB_PRESSURE_MODE".getenv ? "both").asSymbol;
var rows=List.new,serial=1100,ids=(bass:1001,lead:1002,glint:1003,space:1004);
var bus=16,group=1000,beatSeconds=60/116,duration=32*beatSeconds;
var append={ |time,message| rows.add([time,message]) };
var allocate={serial=serial+1;serial},score;
if(tracePath.isNil or: {oscPath.isNil}) {Error("LB_TRACE and LB_SCORE_OSC are required").throw};
if([\drums,\both].includes(mode).not) {Error("Unknown LB_PRESSURE_MODE").throw};
(directory +/+ "sampled-pressure-engine.scd").load;
~lbDefinitions.do { |def| append.(0,[\d_recv,def.asBytes]) };
~lbWTBufferMessages.do { |msg| append.(0,msg) };
~lbPressureSamplePaths.do { |path,index| append.(0,[\b_allocRead,32+index,path]) };
append.(0.02,[\g_new,group,0,0]);
[
    [\s_new,\lbWTBass,ids.bass,1,group,\out,bus],
    [\s_new,\lbWTFX,ids.lead,1,group,\in,bus+4,\throwIn,bus+8,
        \out,bus,\beat,beatSeconds],
    [\s_new,\lbToneChannel,ids.glint,1,group,\in,bus+6,\out,bus,\gain,0.37],
    [\s_new,\lbPressureDrumChannel,1005,1,group,\in,bus+10,\out,bus],
    [\s_new,\lbSpace,ids.space,1,group,\in,bus,\beat,beatSeconds]
].do { |msg| append.(0.04,msg) };
File.readAllString(tracePath).split(Char.nl).do { |line|
    if(line.size>0) {
        var fields=line.split(Char.tab),frame=fields[0].asInteger;
        if(frame>=128 and: {frame<256}) {
            ~lbCommands.(fields[1],fields.copyRange(2,fields.size-1).collect(_.asInteger),
                frame,bus,group,ids,allocate,beatSeconds).do { |entry|
                append.(0.1+((frame-128)*beatSeconds/4)+entry[0],entry[1]);
            };
        };
    };
};
append.(0.1+duration,[\n_set,ids.bass,\amp,0]);
append.(0.1+duration,[\n_set,ids.space,\gate,0]);
append.(0.1+duration+6.1,[\n_free,group]);
(Array.series(12,0,1)++[32,33]).do { |index| append.(0.11+duration+6.1,[\b_free,index]) };
append.(0.12+duration+6.1,[0]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(oscPath,TempoClock.new(1));
["LB_PRESSURE_EXPORTED",mode,oscPath,score.endTime].postln;
0.exit;
)
