// Raise the accepted processed shaker contribution; hold all other audio fixed.
// HTS_LEVEL_OSC, HTS_LEVEL_SOURCE:8ch reference/background/shaker/fugue.
(
var output="HTS_LEVEL_OSC".getenv,source="HTS_LEVEL_SOURCE".getenv;
var seconds=("HTS_LEVEL_SECONDS".getenv ? "22.1354583333333").asFloat;
var rows=List.new,definition,score,setup=0.1,finish=setup+seconds+0.04;
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_LEVEL_OSC and HTS_LEVEL_SOURCE").throw};
definition=SynthDef(\htsShakerLevelV6,{ |buf=0,out=0,shakerDb=8|
    var x=PlayBuf.ar(8,buf,BufRateScale.kr(buf));
    var reference=[x[0],x[1]],background=[x[2],x[3]],shaker=[x[4],x[5]]*shakerDb.dbamp;
    Out.ar(out,background+shaker);
    Out.ar(out+2,reference);
    Out.ar(out+4,background);
    Out.ar(out+6,shaker);
    Out.ar(out+8,[x[6],x[7]]);
});
rows.add([0,[\d_recv,definition.asBytes]]);
rows.add([0,[\b_allocRead,0,source]]);
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsShakerLevelV6,2000,0,1000,\shakerDb,8]]);
rows.add([setup+seconds+0.01,[\n_free,1000]]);
rows.add([setup+seconds+0.02,[\b_free,0]]);
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
["HTS_SHAKER_LEVEL_V6_EXPORTED","shakerDb",8,"setup",setup,"sourceSeconds",seconds,"finish",finish].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
