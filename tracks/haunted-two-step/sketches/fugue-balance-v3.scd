// Static balance/depth audition. Exact V2 recorded tone/effects and notes retained.
// HTS_BALANCE_OSC, HTS_BALANCE_SOURCE:8ch reference/drums/direct/wet.
(
var output="HTS_BALANCE_OSC".getenv,source="HTS_BALANCE_SOURCE".getenv;
var seconds=("HTS_BALANCE_SECONDS".getenv ? "22.0954583333333").asFloat;
var setup=0.1,finish=setup+seconds+0.04,rows=List.new,definition,score;
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_BALANCE_OSC and HTS_BALANCE_SOURCE").throw};
if(File.exists(source).not) {Error("Missing frozen V2 stems").throw};
definition=SynthDef(\htsFugueBalanceV3,{ |buf=0,out=0,directDb= -8,wetDb= -5|
    var original=PlayBuf.ar(8,buf,BufRateScale.kr(buf));
    var reference=[original[0],original[1]],drums=[original[2],original[3]];
    var direct=[original[4],original[5]]*directDb.dbamp;
    var wet=[original[6],original[7]]*wetDb.dbamp;
    var music=direct+wet;
    Out.ar(out,drums+music);
    Out.ar(out+2,reference);
    Out.ar(out+4,drums);
    Out.ar(out+6,music);
    Out.ar(out+8,wet);
});
rows.add([0,[\d_recv,definition.asBytes]]);
rows.add([0,[\b_allocRead,0,source]]);
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsFugueBalanceV3,2000,0,1000,\directDb,-8,\wetDb,-5]]);
rows.add([setup+seconds+0.01,[\n_free,1000]]);
rows.add([setup+seconds+0.02,[\b_free,0]]);
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(output,TempoClock.new(1));
["HTS_FUGUE_BALANCE_V3_EXPORTED","directDb",-8,"wetDb",-5,
    "drumsDb",0,"setup",setup,"sourceSeconds",seconds,"finish",finish].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
