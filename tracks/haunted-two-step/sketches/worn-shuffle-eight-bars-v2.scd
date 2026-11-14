// Focused listening alternative: weather the exact V1 recorded stems.
// Required: HTS_MUD_OSC, HTS_SOURCE_RAW (the frozen V1 six-channel raw WAV).
// Eight-channel output: candidate, untouched reference, dirty drums, dirty music.
(
var output="HTS_MUD_OSC".getenv, source="HTS_SOURCE_RAW".getenv;
var duration=22.096, setup=0.10, finish=setup+duration+0.04;
var rows=List.new, definitions, score;
try {
if(output.isNil or: {source.isNil}) {Error("Set HTS_MUD_OSC and HTS_SOURCE_RAW").throw};
if(File.exists(source).not) {Error("Missing frozen V1 recording: "++source).throw};
definitions=[
    SynthDef(\htsWornPrintV2,{ |buf=0,out=0,seconds=22.096|
        var original,drums,music,dust,drumBody,smear,room,wow,flutter;
        var mid,side,dirtyDrums,dirtyMusic,fade,surfaceFade,thickness;
        RandSeed.ir(1,82167);
        original=PlayBuf.ar(6,buf,BufRateScale.kr(buf));
        drums=[original[2],original[3]];
        music=[original[4],original[5]];

        // Restrained, continuous media drift; no new/requantized note events.
        wow=SinOsc.kr(0.28,0.4)*0.0007+LFNoise1.kr(0.65)*0.00045;
        flutter=SinOsc.kr(5.7,1.1)*0.000035;
        drums=DelayC.ar(drums,0.02,0.0035+wow+flutter);
        music=DelayC.ar(music,0.02,0.0035+wow+flutter);

        // Push the low mids into soft, asymmetrical saturation and lose the sheen.
        drumBody=BPeakEQ.ar(drums,310,0.85,3.5);
        drumBody=BHiShelf.ar(drumBody,2600,0.7,-5.5);
        thickness=((drumBody*4.4+0.08).tanh-0.08.tanh)/3.4;
        drumBody=LPF.ar((thickness*0.75)+(drumBody*0.25),3850);
        smear=AllpassC.ar(drumBody,0.06,[0.0137,0.0199],0.09);
        room=FreeVerb2.ar(drumBody[0],drumBody[1],1,0.62,0.82);
        room=LPF.ar(HPF.ar(room,180),2100);
        dirtyDrums=(drumBody*0.82)+(smear*0.18)+(room*0.16);
        dirtyDrums=dirtyDrums*SinOsc.kr(0.83,0.7).range(0.97,1.02);

        // The harmony and bass share the worn medium and a narrower, murkier image.
        music=LPF.ar(((music*3.2+0.045).tanh-0.045.tanh)/2.6,1900);
        mid=(music[0]+music[1])*0.5;
        side=(music[0]-music[1])*0.5*0.60;
        dirtyMusic=[mid+side,mid-side];
        dirtyMusic=BPeakEQ.ar(dirtyMusic,460,0.8,1.7);

        // Quiet procedural surface grain, rather than another acquired sample.
        surfaceFade=EnvGen.kr(Env([0,0,1,1,1,0,0],
            [0.35,0.12,0.18,seconds-1.85,0.65,0.55],[0,0,1,0,-4,0]));
        dust=LPF.ar(HPF.ar(PinkNoise.ar(0.0036),170),2400);
        dust=dust+LPF.ar(Dust2.ar(18)*0.009,1750);
        dust=dust+BPF.ar(BrownNoise.ar(0.002),390,0.6);
        dirtyDrums=dirtyDrums+Pan2.ar(dust*surfaceFade,-0.07);
        fade=EnvGen.kr(Env([1,1,0,0],[seconds-1.2,0.65,0.55],[0,-4,0]));
        dirtyDrums=LeakDC.ar(dirtyDrums)*fade;
        dirtyMusic=LeakDC.ar(dirtyMusic)*fade;

        Out.ar(out,dirtyDrums+dirtyMusic);
        Out.ar(out+2,[original[0],original[1]]);
        Out.ar(out+4,dirtyDrums);
        Out.ar(out+6,dirtyMusic);
    })
];
definitions.do { |definition| rows.add([0,[\d_recv,definition.asBytes]]) };
rows.add([0,[\b_allocRead,0,source]]);
rows.add([0.02,[\g_new,1000,0,0]]);
rows.add([setup,[\s_new,\htsWornPrintV2,2000,0,1000,\seconds,duration]]);
rows.add([setup+duration+0.01,[\n_free,1000]]);
rows.add([setup+duration+0.02,[\b_free,0]]);
rows.add([finish,[0]]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(output,TempoClock.new(1));
["HTS_WORN_V2_EXPORTED","source",source,"setup",setup,
    "sourceDuration",duration,"finish",finish,"noiseSeed",82167].postln;
0.exit;
} { |error| error.reportError;1.exit };
)
