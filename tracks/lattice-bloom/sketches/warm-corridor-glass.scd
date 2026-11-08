// KOL-43. Sound-only alternative: accepted notes/harmony/space, new foreground.
// LB_CORRIDOR_SCORE_OSC is required. New native Orca trace supplies the theme.
(
var directory=thisProcess.nowExecutingPath.dirname;
var output="LB_CORRIDOR_SCORE_OSC".getenv;
var trace=directory +/+ "../docs/warm-corridor-trace.tsv";
var samples=directory +/+ "../samples/warm-corridor";
var beat=60/72,body=32*beat,leadIn=0.35,tail=17.2,end;
var rows=List.new,serial=2100,events=List.new,score;
var scale=[0,2,4,6,7,9,11],initial=[60,63,67,70,74];
var add={ |time,message| rows.add([time,message]) };
var voice={ |at,midi,until,pan=0,index=0,amp=0.036,out=16,attack=2.5,release=5.5|
    serial=serial+1;
    add.(leadIn+at,[\s_new,\lbCorridorVowel,serial,0,1002,
        \out,out,\midi,midi,\amp,amp,\pan,pan,\voice,index,
        \attack,attack,\hold,(until-at-attack).max(0.02),\release,release,
        \hp,if(out==18,45,110),\cutoff,if(out==18,620,2250),
        \detune,if(out==18,0,0.0012)]);
    events.add([leadIn+at,"vowel",midi,until-at,release,amp,pan]);
};
if(output.isNil) {Error("LB_CORRIDOR_SCORE_OSC is required for this offline sketch").throw};
(directory +/+ "warm-corridor-glass-voices.scd").load;
end=leadIn+body+tail;
~lbCorridorDefinitions.do { |def| add.(0,[\d_recv,def.asBytes]) };
[directory +/+ "../samples/corridor-glass/glass.wav",samples +/+ "vowel-uw.wav",samples +/+ "vowel-aa.wav"].do { |samplePath,i|
    add.(0.01,[\b_allocRead,i,samplePath]);
};
add.(0.02,[\g_new,1000,0,0]);add.(0.025,[\g_new,1002,0,1000]);
add.(0.04,[\s_new,\lbCorridorSpace,1001,1,1000,\body,body]);
// A fixed A-flat floor. All other harmonic voice changes are upward.
voice.(0,44,body,0,9,0.065,18,2.8,5.5);
File.readAllString(trace).split(Char.nl).do { |line|
    if(line.size>0) {
        var f=line.split(Char.tab),frame=f[0].asInteger,path=f[1],at=frame*beat/4;
        if(path=="/c") {
            var field=f[2].asInteger;
            if(field==0) {
                initial.do { |midi,i|
                    var until=if(i<3,(i+1)*8*beat,body);
                    voice.(at,midi,until,[-0.34,-0.18,0.17,0.31,0.05][i],i,
                        if(i==4,0.027,0.036),16,2.5,if(i<3,3.5,5.5));
                };
            } {
                voice.(at,[65,72,79][field-1],body,[-0.28,0.23,0.36][field-1],
                    field+4,if(field==3,0.027,0.036),16,3.8,5.5);
            };
            events.add([leadIn+at,"field",field]);
        };
        if(path=="/p") {
            var degree=f[3].asInteger;
            var midi=68+scale.wrapAt(degree)+(12*degree.div(7));
            var pan=if(degree.even,-0.16,0.16);
            [[0,0,0.16,pan,2600],[1.17,0,0.055,pan.neg*3.6,2050],
                [2.83,12,0.028,if(degree.even,0.76,-0.76),1700]].do { |echo|
                serial=serial+1;
                add.(leadIn+at+echo[0]-(1024/48000),[\s_new,\lbCorridorGlass,serial,0,1002,
                    \buf,0,\midi,midi+echo[1],\amp,echo[2],\pan,echo[3],\cutoff,echo[4]]);
                events.add([leadIn+at+echo[0],if(echo[0]==0,"melody","reflection"),
                    midi+echo[1],echo[2],echo[3]]);
            };
        };
    };
};
add.(end-5,[\n_set,1001,\gate,0]);
add.(end-0.5,[\n_free,1000]);
3.do { |i| add.(end-0.3,[\b_free,i]) };
add.(end,[0]);
score=Score.new;score.score=rows.asArray;score.sort;
score.write(output,TempoClock.new(1));
events.do { |event| (["LB_CORRIDOR_EVENT"]++event).postln };
["LB_CORRIDOR_EXPORTED",output,body,end,events.size].postln;
0.exit;
)
