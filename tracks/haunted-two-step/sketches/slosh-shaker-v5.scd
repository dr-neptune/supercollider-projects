// Continuous excitation reader/modal shell. Host score owns group and cleanup.
(
var output="HTS_SLOSH_OSC".getenv,source="HTS_SLOSH_EXCITATION".getenv;
var rows=List.new,definitions,score;
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_SLOSH_OSC and HTS_SLOSH_EXCITATION").throw};
definitions=[
    SynthDef(\htsSloshShakerV5,{ |out=16,send=20,buf=40,amp=1,position=0.04|
        var x=PlayBuf.ar(4,buf,BufRateScale.kr(buf),1,position*BufSampleRate.kr(buf));
        var contacts=x[0]+x[1],shell,sand,body;
        shell=Mix(Ringz.ar(contacts*0.018,[2250,3650,5900],
            [0.0028,0.0020,0.0012],[1,0.66,0.30]));
        sand=HPF.ar((contacts*0.6)+(x[2]*0.45),1700);
        body=LPF.ar(LeakDC.ar(sand+(shell*0.45)),7200)*amp;
        body=Pan2.ar(body,0)+(Pan2.ar(BPF.ar(x[0]-x[1],3200,0.8)*amp*0.07,0.25));
        Out.ar(out,body);Out.ar(send,body*0.035);
    }),
    SynthDef(\htsShakerSoloV5,{ |in=16,out=0|
        Out.ar(out,In.ar(in,2));
    })
];
definitions.do { |d| rows.add([0,[\d_recv,d.asBytes]]) };
rows.add([0,[\b_allocRead,40,source]]);
rows.add([0.04,[\s_new,\htsSloshShakerV5,9000,0,1000,\buf,40,\amp,1,\position,0.04]]);
score=Score.new;score.score=rows.asArray;score.sort;score.write(output,TempoClock.new(1));
["HTS_SLOSH_V5_COMPONENT_EXPORTED","continuous",true,"buffer",40].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
